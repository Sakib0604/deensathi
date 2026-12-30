import 'package:deensathi/core/auth/auth_providers.dart';
import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/group_khatm/data/group_khatm_providers.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The user's name and groups. Null until they have chosen a name: just
/// looking at the group screens creates no account and reads nothing.
///
/// Changes made here are applied to the state directly, so they cost no
/// extra reads.
class GroupAccountController extends AsyncNotifier<GroupProfile?> {
  @override
  Future<GroupProfile?> build() async {
    final uid = ref.watch(authRepositoryProvider).currentUid;
    if (uid == null) return null;
    final result = await ref.watch(groupKhatmRepositoryProvider).profile(uid);
    return result.getOrThrow();
  }

  /// Signs in the first time, then saves [name] here and in every group.
  Future<Result<void>> saveName(String name) async {
    final signedIn = await ref.read(authRepositoryProvider).signIn();
    switch (signedIn) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final uid):
        final saved = await ref
            .read(groupKhatmRepositoryProvider)
            .saveDisplayName(uid, name);
        if (saved is Ok) {
          final known = state.value;
          state = AsyncData(
            known?.renamed(name) ?? GroupProfile(uid: uid, displayName: name),
          );
        }
        return saved;
    }
  }

  /// Takes a group the user can't open any more off their list.
  Future<Result<void>> forget(String groupId) async {
    final profile = state.value;
    if (profile == null) return const Err(AppFailure(FailureType.notFound));
    final result = await ref
        .read(groupKhatmRepositoryProvider)
        .forget(groupId, profile.uid);
    if (result is Ok) left(groupId);
    return result;
  }

  void joined(String groupId, {bool owned = false}) =>
      _change((p) => p.withGroup(groupId, owned: owned));

  void left(String groupId) => _change((p) => p.withoutGroup(groupId));

  void handedOver(String groupId) => _change((p) => p.withoutOwning(groupId));

  void _change(GroupProfile Function(GroupProfile) change) {
    final profile = state.value;
    if (profile != null) state = AsyncData(change(profile));
  }
}

final groupAccountProvider =
    AsyncNotifierProvider<GroupAccountController, GroupProfile?>(
      GroupAccountController.new,
      // The screen offers "try again"; repeating by itself would only use up
      // the daily free reads.
      retry: (_, _) => null,
    );
