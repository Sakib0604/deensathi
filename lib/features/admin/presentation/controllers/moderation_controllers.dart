import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/admin/data/admin_providers.dart';
import 'package:deensathi/features/admin/domain/entities/audit_entry.dart';
import 'package:deensathi/features/admin/domain/entities/moderation.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/repositories/moderation_repository.dart';
import 'package:deensathi/features/admin/presentation/controllers/staff_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Read once and again on "Refresh", not live: the panel shares the app's
// daily free reads. "Try again" is a button for the same reason.

final reportQueueProvider = FutureProvider.autoDispose<List<ReportCase>>(
  (ref) async => ReportCase.queue(
    (await ref.watch(moderationRepositoryProvider).openReports()).getOrThrow(),
  ),
  retry: (_, _) => null,
);

final moderatedGroupProvider = FutureProvider.autoDispose
    .family<ModeratedGroup?, String>(
      (ref, id) async =>
          (await ref.watch(moderationRepositoryProvider).group(id))
              .getOrThrow(),
      retry: (_, _) => null,
    );

final moderatedUserProvider = FutureProvider.autoDispose
    .family<ModeratedUser?, String>(
      (ref, uid) async =>
          (await ref.watch(moderationRepositoryProvider).user(uid))
              .getOrThrow(),
      retry: (_, _) => null,
    );

final blockedUsersProvider = FutureProvider.autoDispose<List<ModeratedUser>>(
  (ref) async => (await ref.watch(moderationRepositoryProvider).blockedUsers())
      .getOrThrow(),
  retry: (_, _) => null,
);

final auditLogProvider = FutureProvider.autoDispose<List<AuditEntry>>(
  (ref) async =>
      (await ref.watch(moderationRepositoryProvider).auditLog()).getOrThrow(),
  retry: (_, _) => null,
);

/// Runs one moderation action at a time. The state is true meanwhile.
class ModerationController extends Notifier<bool> {
  @override
  bool build() => false;

  /// Null when another action is still running.
  Future<Result<void>?> run(
    Future<Result<void>> Function(ModerationRepository, Staff by) action,
  ) async {
    if (state) return null;
    final by = ref.read(staffProvider).value;
    if (by == null) return const Err(AppFailure(FailureType.unauthorized));
    state = true;
    final result = await action(ref.read(moderationRepositoryProvider), by);
    // Also after a refusal: the page was probably out of date.
    ref
      ..invalidate(reportQueueProvider)
      ..invalidate(moderatedGroupProvider)
      ..invalidate(moderatedUserProvider)
      ..invalidate(blockedUsersProvider)
      ..invalidate(auditLogProvider);
    state = false;
    return result;
  }
}

final moderationControllerProvider =
    NotifierProvider<ModerationController, bool>(ModerationController.new);
