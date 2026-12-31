import 'package:deensathi/core/auth/auth_providers.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/group_khatm/data/group_khatm_providers.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_account_controller.dart';
import 'package:deensathi/features/tracker/presentation/controllers/tracker_sync_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Deletes the online account. The state is true while it runs. If it stops
/// halfway (no internet), running it again finishes the rest.
class AccountDeletionController extends Notifier<bool> {
  @override
  bool build() => false;

  /// Null when it is already running. `forbidden` for a blocked user, who is
  /// out of every group by then but keeps the account.
  Future<Result<void>?> run() async {
    if (state) return null;
    state = true;
    final result = await _delete();
    // Also after a failure: some groups may already be gone.
    ref.invalidate(groupAccountProvider);
    state = false;
    return result;
  }

  Future<Result<void>> _delete() async {
    final auth = ref.read(authRepositoryProvider);
    final uid = auth.currentUid;
    if (uid == null) return const Ok(null);
    // The data first: without the sign-in nobody could delete it.
    final stopped = await ref.read(trackerSyncProvider.notifier).turnOff();
    if (stopped is Err) return stopped;
    final erased = await ref
        .read(groupKhatmRepositoryProvider)
        .deleteProfile(uid);
    return erased is Ok ? auth.deleteAccount() : erased;
  }
}

final accountDeletionProvider =
    NotifierProvider<AccountDeletionController, bool>(
      AccountDeletionController.new,
    );

/// Whether this phone has an online account, even one without a name yet.
final hasAccountProvider = Provider.autoDispose<bool>((ref) {
  ref.watch(groupAccountProvider);
  return ref.watch(authRepositoryProvider).currentUid != null;
});
