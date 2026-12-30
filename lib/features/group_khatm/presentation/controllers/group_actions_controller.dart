import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/group_khatm/data/group_khatm_providers.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_settings.dart';
import 'package:deensathi/features/group_khatm/domain/repositories/group_khatm_repository.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_account_controller.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Everything a member or owner does inside one group. The state is true
/// while a change is being sent; further taps are ignored until then.
///
/// Every method returns null when it was ignored.
class GroupActionsController extends Notifier<bool> {
  GroupActionsController(this.groupId);

  final String groupId;

  @override
  bool build() => false;

  Future<Result<void>?> claim(int juz) =>
      _run((repo, group, uid) => repo.claim(group, juz, uid));

  Future<Result<void>?> release(int juz) =>
      _run((repo, group, uid) => repo.release(group, juz, uid));

  Future<Result<void>?> markDone(int juz) =>
      _run((repo, group, uid) => repo.markDone(group, juz, uid));

  Future<Result<void>?> undoDone(int juz) =>
      _run((repo, group, uid) => repo.undoDone(group, juz, uid));

  Future<Result<void>?> assign(int juz, String memberUid) =>
      _run((repo, group, _) => repo.assign(group, juz, memberUid));

  Future<Result<void>?> splitEvenly() =>
      _run((repo, group, _) => repo.splitEvenly(group));

  Future<Result<void>?> replaceInvite() =>
      _run((repo, group, _) => repo.replaceInvite(group));

  Future<Result<void>?> removeMember(String memberUid) =>
      _run((repo, group, _) => repo.removeMember(group, memberUid));

  Future<Result<void>?> handOver(String memberUid) => _run(
    (repo, group, _) => repo.handOver(group, memberUid),
    onOk: (account) => account.handedOver(groupId),
  );

  Future<Result<void>?> startRound(DateTime deadline) =>
      _run((repo, group, _) => repo.startRound(group, deadline));

  Future<Result<void>?> leave() => _run(
    (repo, group, uid) => repo.leave(group, uid),
    onOk: (account) => account.left(groupId),
    closes: true,
  );

  Future<Result<void>?> delete() => _run(
    (repo, group, _) => repo.delete(group),
    onOk: (account) => account.left(groupId),
    closes: true,
  );

  /// Reports the group, or one member of it.
  Future<Result<void>?> report(ReportReason reason, {String? memberUid}) =>
      _run(
        (repo, group, uid) => repo.report(
          group,
          reporterUid: uid,
          reason: reason,
          memberUid: memberUid,
        ),
      );

  /// [closes]: the user is out of the group afterwards, so the state stays
  /// busy and the screen keeps the last picture until it has closed.
  Future<Result<void>?> _run(
    Future<Result<void>> Function(GroupKhatmRepository, GroupKhatm, String uid)
    action, {
    void Function(GroupAccountController)? onOk,
    bool closes = false,
  }) async {
    final group = ref.read(groupProvider(groupId)).value;
    final uid = ref.read(groupAccountProvider).value?.uid;
    if (state || group == null || uid == null) return null;
    final account = ref.read(groupAccountProvider.notifier);
    state = true;
    final result = await action(
      ref.read(groupKhatmRepositoryProvider),
      group,
      uid,
    );
    if (result is Ok) onOk?.call(account);
    if (ref.mounted && !(closes && result is Ok)) state = false;
    return result;
  }
}

final groupActionsProvider = NotifierProvider.autoDispose
    .family<GroupActionsController, bool, String>(GroupActionsController.new);
