import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/document_store.dart';
import 'package:deensathi/core/firestore/firebase_failure.dart';
import 'package:deensathi/features/admin/data/moderation_dto.dart';
import 'package:deensathi/features/admin/domain/entities/moderation.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/repositories/moderation_repository.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_input.dart';

class FirestoreModerationRepository implements ModerationRepository {
  const FirestoreModerationRepository(this._store);

  final DocumentStore _store;

  static const String _auditEntries = 'admin/audit/entries';
  static const int _auditPage = 50;

  static String _user(String uid) => 'users/$uid';
  static String _group(String id) => 'groups/$id';

  @override
  Future<Result<List<Report>>> openReports() => _run(() async {
    final docs = await _store.list('reports', where: ('status', 'open'));
    return [for (final d in docs) ?ModerationDto.report(d.id, d.data)];
  });

  @override
  Future<Result<ModeratedGroup?>> group(String id) =>
      _run(() => _readGroup(id));

  @override
  Future<Result<ModeratedUser?>> user(String uid) => _run(() async {
    final data = await _store.get(_user(uid));
    return data == null ? null : ModerationDto.user(uid, data);
  });

  @override
  Future<Result<List<ModeratedUser>>> blockedUsers() => _run(() async {
    final docs = await _store.list('users', where: ('blocked', true));
    return [for (final d in docs) ?ModerationDto.user(d.id, d.data)];
  });

  @override
  Future<Result<void>> resetUserName(Staff by, String uid) =>
      _takeName(by, uid, ModerationAction.resetUserName);

  @override
  Future<Result<void>> blockUser(Staff by, String uid) =>
      _takeName(by, uid, ModerationAction.blockUser);

  /// The profile and every group in one write, so no copy of the name stays.
  Future<Result<void>> _takeName(
    Staff by,
    String uid,
    ModerationAction action,
  ) => _run(() async {
    final data = await _store.get(_user(uid));
    final user = data == null ? null : ModerationDto.user(uid, data);
    if (user == null) throw const AppFailure(FailureType.notFound);
    final groups = await Future.wait(user.groupIds.map(_readGroup));
    await _store.commit([
      DocUpdate(_user(uid), {
        'displayName': NeutralNames.user,
        if (action == ModerationAction.blockUser) 'blocked': true,
      }),
      // Their own list may still name a group they are no longer in.
      for (final g in groups.nonNulls)
        if (g.members.containsKey(uid))
          DocUpdate(_group(g.id), {'members.$uid.name': NeutralNames.user}),
      ..._audit(by, action, uid),
    ]);
  });

  @override
  Future<Result<void>> unblockUser(Staff by, String uid) => _run(
    () => _store.commit([
      DocUpdate(_user(uid), {'blocked': false}),
      ..._audit(by, ModerationAction.unblockUser, uid),
    ]),
  );

  @override
  Future<Result<void>> resetGroupName(Staff by, String groupId) => _run(
    () => _store.commit([
      DocUpdate(_group(groupId), {'name': NeutralNames.group}),
      ..._audit(by, ModerationAction.resetGroupName, groupId),
    ]),
  );

  @override
  Future<Result<void>> deleteGroup(Staff by, String groupId) => _run(() async {
    // The invite code may have been replaced since the screen was opened.
    final group = await _readGroup(groupId);
    if (group == null) return;
    await _store.commit([
      DocDelete(_group(groupId)),
      DocDelete('inviteCodes/${group.inviteCode}'),
      ..._audit(by, ModerationAction.deleteGroup, groupId),
    ]);
  });

  @override
  Future<Result<void>> close(
    Staff by,
    ReportCase reportCase, {
    required bool dismissed,
  }) => _run(
    () => _store.commit([
      for (final r in reportCase.reports)
        DocUpdate('reports/${r.id}', {
          'status': dismissed ? 'dismissed' : 'resolved',
        }),
      ..._audit(
        by,
        dismissed
            ? ModerationAction.dismissReports
            : ModerationAction.resolveReports,
        reportCase.target.id,
      ),
    ]),
  );

  @override
  Future<Result<List<AuditEntry>>> auditLog() => _run(() async {
    final docs = await _store.list(
      _auditEntries,
      newestBy: 'at',
      limit: _auditPage,
    );
    return [for (final d in docs) ?ModerationDto.audit(d.data)];
  });

  Future<ModeratedGroup?> _readGroup(String id) async {
    final data = await _store.get(_group(id));
    return data == null ? null : ModerationDto.group(id, data);
  }

  /// The entry, and the mark that tells the rules which entry it is.
  static List<DocWrite> _audit(
    Staff by,
    ModerationAction action,
    String targetId,
  ) {
    final id = GroupInput.newInviteCode(); // 128 random bits
    return [
      DocCreate('$_auditEntries/$id', {
        'action': action.name,
        'targetId': targetId,
        'actorUid': by.uid,
        'actorRole': by.role?.name,
        'at': const ServerTime(),
      }),
      DocCreate('admin/staff/marks/${by.uid}', {'auditId': id}),
    ];
  }

  static Future<Result<T>> _run<T>(Future<T> Function() action) async {
    try {
      return Ok(await action());
    } on Object catch (e) {
      return Err(firebaseFailure(e));
    }
  }
}
