import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_profile.dart';

/// Reads group documents. Anything unexpected inside a group (an unknown
/// juz, a half-written claim) is skipped, so one bad entry can't hide the
/// whole group; a missing main field makes the document unreadable.
abstract final class GroupDto {
  static GroupKhatm? group(String id, Map<String, Object?> d) {
    if (d case {
      'name': final String name,
      'ownerUid': final String ownerUid,
      'splitMode': final String splitMode,
      'deadline': final DateTime deadline,
      'maxMembers': final int maxMembers,
      'status': final String status,
      'round': final int round,
      'inviteCode': final String inviteCode,
      'members': final Map<Object?, Object?> members,
      'juz': final Map<Object?, Object?> juz,
    }) {
      return GroupKhatm(
        id: id,
        name: name,
        ownerUid: ownerUid,
        splitMode: SplitMode.values.asNameMap()[splitMode] ?? SplitMode.choose,
        deadline: deadline,
        maxMembers: maxMembers,
        // An unknown status is treated as read-only.
        status: GroupStatus.values.asNameMap()[status] ?? GroupStatus.archived,
        round: round,
        inviteCode: inviteCode,
        members: {
          for (final e in members.entries)
            if (e case MapEntry(
              key: final String uid,
              value: {
                'name': final String name,
                'joinedAt': final DateTime joinedAt,
              },
            ))
              uid: GroupMember(uid: uid, name: name, joinedAt: joinedAt),
        },
        juz: {
          for (final e in juz.entries)
            if ((int.tryParse('${e.key}'), e.value) case (
              final int number && >= 1 && <= GroupKhatm.juzCount,
              {'uid': final String uid, 'status': final String status},
            ))
              if (JuzStatus.values.asNameMap()[status] case final s?)
                number: JuzClaim(uid: uid, status: s),
        },
      );
    }
    return null;
  }

  static GroupProfile? profile(String uid, Map<String, Object?> d) {
    if (d case {'displayName': final String name}) {
      return GroupProfile(
        uid: uid,
        displayName: name,
        isBlocked: d['blocked'] == true,
        groupIds: _strings(d['groupIds']),
        ownedGroupIds: _strings(d['ownedGroupIds']),
      );
    }
    return null;
  }

  static List<String> _strings(Object? value) =>
      value is List ? value.whereType<String>().toList() : const [];
}
