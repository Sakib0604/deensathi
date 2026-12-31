import 'package:deensathi/core/auth/auth_providers.dart';
import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/group_khatm/data/group_khatm_providers.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_account_controller.dart';
import 'package:deensathi/features/tracker/presentation/controllers/tracker_sync_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Signing in with Google and out again. The state is true while it runs.
class GoogleAccountController extends Notifier<bool> {
  @override
  bool build() => false;

  /// Null when something is already running. `conflict` when the Google
  /// account already has an account and this phone is still in groups with
  /// its own: joining the two isn't possible, so the user leaves them first.
  Future<Result<void>?> signIn() => _run(
    () => ref.read(authRepositoryProvider).signInWithGoogle(leaveOld: _leave),
  );

  /// The online tracker copy and groups stay; this phone stops syncing.
  Future<Result<void>?> signOut() => _run(() async {
    final result = await ref.read(authRepositoryProvider).signOut();
    if (result is Ok) {
      await ref.read(trackerSyncProvider.notifier).stopHere();
    }
    return result;
  });

  Future<Result<void>> _leave(String uid) async {
    final groups = ref.read(groupKhatmRepositoryProvider);
    switch (await groups.profile(uid)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final profile):
        return profile != null && profile.groupIds.isNotEmpty
            ? const Err(AppFailure(FailureType.conflict))
            : groups.deleteProfile(uid);
    }
  }

  Future<Result<void>?> _run(Future<Result<void>> Function() action) async {
    if (state) return null;
    state = true;
    final result = await action();
    ref.invalidate(groupAccountProvider);
    state = false;
    return result;
  }
}

final googleAccountProvider = NotifierProvider<GoogleAccountController, bool>(
  GoogleAccountController.new,
);

/// The Google address on this phone, or null.
final googleEmailProvider = Provider.autoDispose<String?>((ref) {
  ref.watch(groupAccountProvider);
  return ref.watch(authRepositoryProvider).googleEmail;
});
