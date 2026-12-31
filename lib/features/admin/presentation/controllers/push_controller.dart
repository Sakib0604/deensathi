import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/admin/data/admin_providers.dart';
import 'package:deensathi/features/admin/domain/entities/push_request.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/repositories/push_repository.dart';
import 'package:deensathi/features/admin/presentation/controllers/moderation_controllers.dart';
import 'package:deensathi/features/admin/presentation/controllers/staff_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final latestPushProvider = FutureProvider.autoDispose<PushRequest?>(
  (ref) async =>
      (await ref.watch(pushRepositoryProvider).latest()).getOrThrow(),
  retry: (_, _) => null,
);

/// Queues and withdraws messages; the state is true while one is running.
class PushController extends Notifier<bool> {
  @override
  bool build() => false;

  Future<Result<void>?> queue(PushMessageDraft message) =>
      _run((repo, by) => repo.queue(by, message));

  Future<Result<void>?> withdraw() => _run((repo, by) => repo.withdraw(by));

  /// Null when another action is still running.
  Future<Result<void>?> _run(
    Future<Result<void>> Function(PushRepository, Staff by) action,
  ) async {
    if (state) return null;
    final by = ref.read(staffProvider).value;
    if (by == null) return const Err(AppFailure(FailureType.unauthorized));
    state = true;
    final result = await action(ref.read(pushRepositoryProvider), by);
    if (!ref.mounted) return result;
    state = false;
    ref
      ..invalidate(latestPushProvider)
      ..invalidate(auditLogProvider);
    return result;
  }
}

final pushControllerProvider =
    NotifierProvider.autoDispose<PushController, bool>(PushController.new);
