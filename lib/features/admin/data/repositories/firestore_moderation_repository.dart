import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/document_store.dart';
import 'package:deensathi/core/firestore/firebase_failure.dart';
import 'package:deensathi/features/admin/data/audit_writes.dart';
import 'package:deensathi/features/admin/data/moderation_dto.dart';
import 'package:deensathi/features/admin/domain/entities/audit_entry.dart';
import 'package:deensathi/features/admin/domain/entities/moderation.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/entities/subject.dart';
import 'package:deensathi/features/admin/domain/repositories/moderation_repository.dart';

class FirestoreModerationRepository implements ModerationRepository {
  const FirestoreModerationRepository(this._store);

  final DocumentStore _store;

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
  Future<Result<Subject?>> find(LookupInput input) => _run(() async {
    if (input.inviteCode case final code?) {
      final invite = await _store.get('inviteCodes/$code');
      final groupId = invite?['groupId'];
      return groupId is String ? GroupSubject(groupId) : null;
    }
    final id = input.id!;
    final [person, group] = await Future.wait([
      _store.get(_user(id)),
      _store.get(_group(id)),
    ]);
    if (person != null) return PersonSubject(id);
    return group == null ? null : GroupSubject(id);
  });

  @override
  Future<Result<void>> resetUserName(Staff by, String uid) =>
      _takeName(by, uid, AuditAction.resetUserName);

  @override
  Future<Result<void>> blockUser(Staff by, String uid) =>
      _takeName(by, uid, AuditAction.blockUser);

  /// The profile and every group in one write, so no copy of the name stays.
  Future<Result<void>> _takeName(Staff by, String uid, AuditAction action) =>
      _run(() async {
        final data = await _store.get(_user(uid));
        final user = data == null ? null : ModerationDto.user(uid, data);
        if (user == null) throw const AppFailure(FailureType.notFound);
        final groups = await Future.wait(user.groupIds.map(_readGroup));
        await _store.commit([
          DocUpdate(_user(uid), {
            'displayName': NeutralNames.user,
            if (action == AuditAction.blockUser) 'blocked': true,
          }),
          // Their own list may still name a group they are no longer in.
          for (final g in groups.nonNulls)
            if (g.members.containsKey(uid))
              DocUpdate(_group(g.id), {'members.$uid.name': NeutralNames.user}),
          ...AuditWrites.of(by, action, uid),
        ]);
      });

  @override
  Future<Result<void>> unblockUser(Staff by, String uid) => _run(
    () => _store.commit([
      DocUpdate(_user(uid), {'blocked': false}),
      ...AuditWrites.of(by, AuditAction.unblockUser, uid),
    ]),
  );

  @override
  Future<Result<void>> resetGroupName(Staff by, String groupId) => _run(
    () => _store.commit([
      DocUpdate(_group(groupId), {'name': NeutralNames.group}),
      ...AuditWrites.of(by, AuditAction.resetGroupName, groupId),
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
      ...AuditWrites.of(by, AuditAction.deleteGroup, groupId),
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
      ...AuditWrites.of(
        by,
        dismissed ? AuditAction.dismissReports : AuditAction.resolveReports,
        reportCase.target.id,
      ),
    ]),
  );

  @override
  Future<Result<List<AuditEntry>>> auditLog() => _run(() async {
    final docs = await _store.list(
      AuditWrites.entries,
      newestBy: 'at',
      limit: _auditPage,
    );
    return [for (final d in docs) ?ModerationDto.audit(d.data)];
  });

  Future<ModeratedGroup?> _readGroup(String id) async {
    final data = await _store.get(_group(id));
    return data == null ? null : ModerationDto.group(id, data);
  }

  static Future<Result<T>> _run<T>(Future<T> Function() action) async {
    try {
      return Ok(await action());
    } on Object catch (e) {
      return Err(firebaseFailure(e));
    }
  }
}
