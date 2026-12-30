import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/document_store.dart';
import 'package:deensathi/core/firestore/firebase_failure.dart';
import 'package:deensathi/features/group_khatm/data/dto/group_dto.dart';
import 'package:deensathi/features/group_khatm/data/group_writes.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_input.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_profile.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_settings.dart';
import 'package:deensathi/features/group_khatm/domain/repositories/group_khatm_repository.dart';

class FirestoreGroupKhatmRepository implements GroupKhatmRepository {
  const FirestoreGroupKhatmRepository(this._store);

  final DocumentStore _store;

  @override
  Future<Result<GroupProfile?>> profile(String uid) => _run(() async {
    final data = await _store.get(GroupWrites.user(uid));
    return data == null ? null : GroupDto.profile(uid, data);
  });

  @override
  Future<Result<void>> saveDisplayName(String uid, String name) =>
      _run(() async {
        final data = await _store.get(GroupWrites.user(uid));
        if (data == null) {
          return _store.commit(GroupWrites.newProfile(uid, name));
        }
        await _store.commit(GroupWrites.renameUser(uid, name));
        final groups = GroupDto.profile(uid, data)?.groupIds ?? const [];
        for (final id in groups) {
          try {
            await _store.commit(GroupWrites.renameInGroup(id, uid, name));
          } on AppFailure catch (e) {
            // No longer in that group, or it is archived: skip it.
            if (e.type != FailureType.forbidden &&
                e.type != FailureType.notFound) {
              rethrow;
            }
          }
        }
      });

  @override
  Future<Result<void>> deleteProfile(String uid) => _run(() async {
    final data = await _store.get(GroupWrites.user(uid));
    if (data == null) return;
    final profile = GroupDto.profile(uid, data);
    for (final id in profile?.groupIds ?? const <String>[]) {
      final group = await _groupOrNull(id);
      final left = group == null
          ? await forget(id, uid)
          : await leave(group, uid);
      left.getOrThrow();
    }
    await _store.commit(GroupWrites.deleteProfile(uid));
  });

  /// Null when the user is no longer in it or it is gone.
  Future<GroupKhatm?> _groupOrNull(String id) async {
    try {
      final data = await _store.get(GroupWrites.group(id));
      return data == null ? null : GroupDto.group(id, data);
    } on AppFailure catch (e) {
      if (e.type == FailureType.forbidden) return null;
      rethrow;
    }
  }

  @override
  Stream<Result<GroupKhatm>> watchGroup(String groupId) async* {
    try {
      await for (final data in _store.watch(GroupWrites.group(groupId))) {
        final group = data == null ? null : GroupDto.group(groupId, data);
        yield group == null
            ? const Err(AppFailure(FailureType.notFound))
            : Ok(group);
      }
    } on Object catch (e) {
      yield Err(firebaseFailure(e));
    }
  }

  @override
  Future<Result<String>> create(GroupProfile owner, GroupSettings settings) =>
      _run(() async {
        if (owner.isBlocked) throw const AppFailure(FailureType.forbidden);
        if (!owner.canCreate) {
          throw const AppFailure(FailureType.limitReached);
        }
        // Same randomness as an invite code: ids can't be guessed either.
        final id = GroupInput.newInviteCode();
        await _store.commit(
          GroupWrites.create(
            id: id,
            code: GroupInput.newInviteCode(),
            owner: owner,
            settings: settings,
          ),
        );
        return id;
      });

  @override
  Future<Result<String>> join(GroupProfile user, String inviteCode) =>
      _run(() async {
        if (!GroupInput.isInviteCode(inviteCode)) {
          throw const AppFailure(FailureType.notFound);
        }
        final invite = await _store.get(GroupWrites.invite(inviteCode));
        final id = invite?['groupId'];
        if (id is! String) throw const AppFailure(FailureType.notFound);
        if (user.groupIds.contains(id)) return id;
        if (user.isBlocked) throw const AppFailure(FailureType.forbidden);
        if (!user.canJoin) throw const AppFailure(FailureType.limitReached);
        await _store.commit(GroupWrites.join(id, inviteCode, user));
        return id;
      });

  @override
  Future<Result<void>> claim(GroupKhatm group, int juz, String uid) => _change(
    group,
    allowed: (g) => g.canClaim(juz, uid),
    writes: (g) => GroupWrites.claim(g.id, juz, uid),
  );

  @override
  Future<Result<void>> release(GroupKhatm group, int juz, String uid) =>
      _change(
        group,
        allowed: (g) => g.canRelease(juz, uid),
        writes: (g) => GroupWrites.release(g.id, juz),
      );

  @override
  Future<Result<void>> markDone(GroupKhatm group, int juz, String uid) =>
      _change(
        group,
        allowed: (g) => g.canMarkDone(juz, uid),
        writes: (g) => GroupWrites.markDone(g, juz, uid),
      );

  @override
  Future<Result<void>> undoDone(GroupKhatm group, int juz, String uid) =>
      _change(
        group,
        allowed: (g) => g.canUndoDone(juz, uid),
        writes: (g) => GroupWrites.undoDone(g.id, juz, uid),
      );

  @override
  Future<Result<void>> leave(GroupKhatm group, String uid) => _change(
    group,
    allowed: (g) => g.isMember(uid),
    writes: (g) => GroupWrites.leave(g, uid),
  );

  @override
  Future<Result<void>> forget(String groupId, String uid) =>
      _run(() => _store.commit(GroupWrites.forget(groupId, uid)));

  @override
  Future<Result<void>> assign(GroupKhatm group, int juz, String memberUid) =>
      _change(
        group,
        allowed: (g) => g.canAssign(juz, memberUid),
        writes: (g) => GroupWrites.claim(g.id, juz, memberUid),
      );

  @override
  Future<Result<void>> splitEvenly(GroupKhatm group) => _change(
    group,
    allowed: (g) => g.status == GroupStatus.active,
    // If someone finishes a juz between two parts, the retry shares out
    // everything again from the newest state.
    commit: (g) async {
      for (final part in GroupWrites.split(g.id, g.evenSplit())) {
        await _store.commit(part);
      }
    },
  );

  @override
  Future<Result<void>> changeSettings(
    GroupKhatm group,
    GroupSettings settings,
  ) =>
      _run(() => _store.commit(GroupWrites.changeSettings(group.id, settings)));

  @override
  Future<Result<void>> replaceInvite(GroupKhatm group) => _change(
    group,
    allowed: (_) => true,
    writes: (g) => GroupWrites.replaceInvite(g, GroupInput.newInviteCode()),
  );

  @override
  Future<Result<void>> removeMember(GroupKhatm group, String memberUid) =>
      _change(
        group,
        allowed: (g) => g.isMember(memberUid) && !g.isOwner(memberUid),
        writes: (g) => GroupWrites.replaceInvite(
          g,
          GroupInput.newInviteCode(),
          removing: memberUid,
        ),
      );

  @override
  Future<Result<void>> handOver(GroupKhatm group, String memberUid) => _change(
    group,
    allowed: (g) => g.isMember(memberUid) && !g.isOwner(memberUid),
    writes: (g) => GroupWrites.handOver(g, memberUid),
  );

  @override
  Future<Result<void>> startRound(GroupKhatm group, DateTime deadline) =>
      _change(
        group,
        allowed: (g) => g.status == GroupStatus.completed,
        writes: (g) => GroupWrites.startRound(g, deadline),
      );

  @override
  Future<Result<void>> delete(GroupKhatm group) =>
      _change(group, allowed: (_) => true, writes: GroupWrites.delete);

  @override
  Future<Result<void>> report(
    GroupKhatm group, {
    required String reporterUid,
    required ReportReason reason,
    String? memberUid,
  }) => _run(
    () => _store.commit(
      GroupWrites.report(
        group.id,
        reporterUid: reporterUid,
        reason: reason,
        memberUid: memberUid,
      ),
    ),
  );

  /// Commits [writes] (or runs [commit]) for [group]; if the server refuses, once more for the
  /// newest version. The rules can't say why they refused, so the domain
  /// rule in [allowed] tells "too late" apart from "try again".
  Future<Result<void>> _change(
    GroupKhatm group, {
    required bool Function(GroupKhatm) allowed,
    List<DocWrite> Function(GroupKhatm)? writes,
    Future<void> Function(GroupKhatm)? commit,
  }) => _run(() async {
    final send = commit ?? (GroupKhatm g) => _store.commit(writes!(g));
    const conflict = AppFailure(FailureType.conflict);
    if (allowed(group)) {
      try {
        return await send(group);
      } on AppFailure catch (e) {
        if (!_mayBeOld.contains(e.type)) rethrow;
      }
    }
    final data = await _store.get(GroupWrites.group(group.id));
    final newest = data == null ? null : GroupDto.group(group.id, data);
    if (newest == null || !allowed(newest)) throw conflict;
    await send(newest);
  });

  static const _mayBeOld = {
    FailureType.forbidden,
    FailureType.conflict,
    FailureType.notFound,
  };

  static Future<Result<T>> _run<T>(Future<T> Function() action) async {
    try {
      return Ok(await action());
    } on Object catch (e) {
      return Err(firebaseFailure(e));
    }
  }
}
