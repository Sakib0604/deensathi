import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/group_khatm/data/group_khatm_providers.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_account_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Joining with an invite code. The state is true while it is being sent.
class GroupJoinController extends Notifier<bool> {
  @override
  bool build() => false;

  /// The joined group's id; null when a join is already running.
  Future<Result<String>?> join(String code) async {
    if (state) return null;
    final profile = ref.read(groupAccountProvider).value;
    if (profile == null) return const Err(AppFailure(FailureType.unknown));
    final account = ref.read(groupAccountProvider.notifier);
    state = true;
    final result = await ref
        .read(groupKhatmRepositoryProvider)
        .join(profile, code);
    if (result case Ok(value: final id)) account.joined(id);
    if (ref.mounted) state = false;
    return result;
  }
}

final groupJoinProvider =
    NotifierProvider.autoDispose<GroupJoinController, bool>(
      GroupJoinController.new,
    );
