import 'package:deensathi/core/firestore/document_store.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_profile.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_settings.dart';

/// The exact writes behind each action. `firebase/firestore.rules` accepts
/// these and little else; test/features/group_khatm/ runs them against it.
abstract final class GroupWrites {
  static String user(String uid) => 'users/$uid';
  static String group(String id) => 'groups/$id';
  static String invite(String code) => 'inviteCodes/$code';

  static const _now = ServerTime();
  static const _remove = RemoveField();

  static List<DocWrite> newProfile(String uid, String name) => [
    DocCreate(user(uid), {
      'displayName': name,
      'provider': 'anonymous',
      'blocked': false,
      'groupIds': const <String>[],
      'ownedGroupIds': const <String>[],
      'syncEnabled': false,
    }),
  ];

  static List<DocWrite> deleteProfile(String uid) => [DocDelete(user(uid))];

  static List<DocWrite> renameUser(String uid, String name) => [
    DocUpdate(user(uid), {'displayName': name}),
  ];

  static List<DocWrite> renameInGroup(String id, String uid, String name) => [
    DocUpdate(group(id), {'members.$uid.name': name}),
  ];

  static List<DocWrite> create({
    required String id,
    required String code,
    required GroupProfile owner,
    required GroupSettings settings,
  }) => [
    DocCreate(group(id), {
      ..._settings(settings),
      'ownerUid': owner.uid,
      'status': GroupStatus.active.name,
      'round': 1,
      'inviteCode': code,
      'members': {owner.uid: _member(owner, code)},
      'juz': const <String, Object?>{},
      'doneCount': 0,
      'lastJuz': '',
      'createdAt': _now,
    }),
    DocCreate(invite(code), {'groupId': id}),
    DocUpdate(user(owner.uid), {
      'groupIds': AddToList(id),
      'ownedGroupIds': AddToList(id),
    }),
  ];

  static List<DocWrite> join(String id, String code, GroupProfile who) => [
    DocUpdate(group(id), {'members.${who.uid}': _member(who, code)}),
    DocUpdate(user(who.uid), {'groupIds': AddToList(id)}),
  ];

  static List<DocWrite> claim(String id, int juz, String uid) =>
      _juz(id, juz, _claim(uid, JuzStatus.claimed));

  static List<DocWrite> release(String id, int juz) => _juz(id, juz, _remove);

  static List<DocWrite> markDone(GroupKhatm g, int juz, String uid) =>
      _juz(g.id, juz, _claim(uid, JuzStatus.done), {
        'doneCount': const Increment(1),
        if (g.doneCount + 1 == GroupKhatm.juzCount)
          'status': GroupStatus.completed.name,
      });

  static List<DocWrite> undoDone(String id, int juz, String uid) => _juz(
    id,
    juz,
    _claim(uid, JuzStatus.claimed),
    {'doneCount': const Increment(-1)},
  );

  /// Three separate commits of ten juz: the rules can't check 30 at once.
  static List<List<DocWrite>> split(String id, Map<int, String> shares) => [
    for (final from in const [1, 11, 21])
      [
        DocUpdate(group(id), {
          for (var n = from; n < from + 10; n++)
            if (shares[n] case final uid?)
              'juz.$n': _claim(uid, JuzStatus.claimed),
          'lastJuz': '$from-${from + 9}',
        }),
      ],
  ];

  static List<DocWrite> leave(GroupKhatm g, String uid) {
    final isOwner = g.isOwner(uid);
    final next = g.successor;
    if (isOwner && next == null) return delete(g);
    return [
      DocUpdate(group(g.id), {
        'members.$uid': _remove,
        if (isOwner) 'ownerUid': next!.uid,
      }),
      _offList(g.id, uid, owned: isOwner),
    ];
  }

  static List<DocWrite> forget(String id, String uid) => [
    _offList(id, uid, owned: true),
  ];

  static List<DocWrite> changeSettings(String id, GroupSettings settings) => [
    DocUpdate(group(id), _settings(settings)),
  ];

  static List<DocWrite> replaceInvite(
    GroupKhatm g,
    String newCode, {
    String? removing,
  }) => [
    DocUpdate(group(g.id), {
      'inviteCode': newCode,
      if (removing != null) 'members.$removing': _remove,
    }),
    DocCreate(invite(newCode), {'groupId': g.id}),
    DocDelete(invite(g.inviteCode)),
  ];

  static List<DocWrite> handOver(GroupKhatm g, String uid) => [
    DocUpdate(group(g.id), {'ownerUid': uid}),
    DocUpdate(user(g.ownerUid), {'ownedGroupIds': RemoveFromList(g.id)}),
  ];

  static List<DocWrite> startRound(GroupKhatm g, DateTime deadline) => [
    DocUpdate(group(g.id), {
      'status': GroupStatus.active.name,
      'round': g.round + 1,
      'juz': const <String, Object?>{},
      'doneCount': 0,
      'lastJuz': '',
      'deadline': deadline,
    }),
  ];

  static List<DocWrite> delete(GroupKhatm g) => [
    DocDelete(group(g.id)),
    DocDelete(invite(g.inviteCode)),
    _offList(g.id, g.ownerUid, owned: true),
  ];

  /// The id holds reporter and target, so a second report changes nothing.
  static List<DocWrite> report(
    String groupId, {
    required String reporterUid,
    required ReportReason reason,
    String? memberUid,
  }) => [
    DocCreate('reports/${reporterUid}_${groupId}_${memberUid ?? 'group'}', {
      'target': {
        'type': memberUid == null ? 'group' : 'member',
        'groupId': groupId,
        'uid': ?memberUid,
      },
      'reason': reason.name,
      'reporterUid': reporterUid,
      'createdAt': _now,
      'status': 'open',
    }),
  ];

  static DocWrite _offList(String id, String uid, {required bool owned}) =>
      DocUpdate(user(uid), {
        'groupIds': RemoveFromList(id),
        if (owned) 'ownedGroupIds': RemoveFromList(id),
      });

  static List<DocWrite> _juz(
    String id,
    int juz,
    Object value, [
    Map<String, Object?> more = const {},
  ]) => [
    DocUpdate(group(id), {'juz.$juz': value, 'lastJuz': '$juz', ...more}),
  ];

  static Map<String, Object?> _claim(String uid, JuzStatus status) => {
    'uid': uid,
    'status': status.name,
    'at': _now,
  };

  static Map<String, Object?> _member(GroupProfile who, String code) => {
    'name': who.displayName,
    'joinedAt': _now,
    'invite': code,
  };

  static Map<String, Object?> _settings(GroupSettings s) => {
    'name': s.name,
    'splitMode': s.splitMode.name,
    'deadline': s.deadline,
    'maxMembers': s.maxMembers,
  };
}
