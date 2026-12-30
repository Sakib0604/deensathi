import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/admin/data/admin_providers.dart';
import 'package:deensathi/features/admin/domain/entities/feature_switch.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/repositories/switches_repository.dart';
import 'package:deensathi/features/admin/presentation/controllers/moderation_controllers.dart';
import 'package:deensathi/features/admin/presentation/controllers/staff_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final switchBoardProvider = FutureProvider.autoDispose<SwitchBoard>(
  (ref) async =>
      (await ref.watch(switchesRepositoryProvider).board()).getOrThrow(),
  retry: (_, _) => null,
);

class SwitchEdit {
  const SwitchEdit({this.draft, this.isBusy = false});

  /// Moved on screen but not queued yet; null when nothing was touched.
  final SwitchValues? draft;
  final bool isBusy;
}

/// What the owner is changing on the switches page.
class SwitchesController extends Notifier<SwitchEdit> {
  @override
  SwitchEdit build() => const SwitchEdit();

  void edit(SwitchValues values) => state = SwitchEdit(draft: values);
  void discard() => state = const SwitchEdit();

  Future<Result<void>?> queue(SwitchValues values) =>
      _run((repo, by) => repo.queue(by, values));

  Future<Result<void>?> withdraw() => _run((repo, by) => repo.withdraw(by));

  Future<Result<void>?> setOnlineOff({required bool isOff}) =>
      _run((repo, by) => repo.setOnlineOff(by, isOff: isOff), keepDraft: true);

  /// Null when another action is still running.
  Future<Result<void>?> _run(
    Future<Result<void>> Function(SwitchesRepository, Staff by) action, {
    bool keepDraft = false,
  }) async {
    if (state.isBusy) return null;
    final by = ref.read(staffProvider).value;
    if (by == null) return const Err(AppFailure(FailureType.unauthorized));
    final draft = state.draft;
    state = SwitchEdit(draft: draft, isBusy: true);
    final result = await action(ref.read(switchesRepositoryProvider), by);
    if (!ref.mounted) return result;
    // A refused change stays on screen, to try again.
    state = SwitchEdit(draft: result is Ok && !keepDraft ? null : draft);
    ref
      ..invalidate(switchBoardProvider)
      ..invalidate(auditLogProvider);
    return result;
  }
}

final switchesControllerProvider =
    NotifierProvider.autoDispose<SwitchesController, SwitchEdit>(
      SwitchesController.new,
    );
