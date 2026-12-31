import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/admin/data/admin_providers.dart';
import 'package:deensathi/features/admin/domain/entities/home_banner.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/repositories/banner_repository.dart';
import 'package:deensathi/features/admin/presentation/controllers/moderation_controllers.dart';
import 'package:deensathi/features/admin/presentation/controllers/staff_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final bannerBoardProvider = FutureProvider.autoDispose<BannerBoard>(
  (ref) async =>
      (await ref.watch(bannerRepositoryProvider).board()).getOrThrow(),
  retry: (_, _) => null,
);

/// Queues and withdraws the message; the state is true while one is running.
class BannerController extends Notifier<bool> {
  @override
  bool build() => false;

  Future<Result<void>?> queue(HomeBanner banner) =>
      _run((repo, by) => repo.queue(by, banner));

  Future<Result<void>?> withdraw() => _run((repo, by) => repo.withdraw(by));

  /// Null when another action is still running.
  Future<Result<void>?> _run(
    Future<Result<void>> Function(BannerRepository, Staff by) action,
  ) async {
    if (state) return null;
    final by = ref.read(staffProvider).value;
    if (by == null) return const Err(AppFailure(FailureType.unauthorized));
    state = true;
    final result = await action(ref.read(bannerRepositoryProvider), by);
    if (!ref.mounted) return result;
    state = false;
    ref
      ..invalidate(bannerBoardProvider)
      ..invalidate(auditLogProvider);
    return result;
  }
}

final bannerControllerProvider =
    NotifierProvider.autoDispose<BannerController, bool>(BannerController.new);
