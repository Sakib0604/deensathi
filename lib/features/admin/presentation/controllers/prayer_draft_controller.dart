import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/features/admin/data/admin_providers.dart';
import 'package:deensathi/features/admin/domain/entities/prayer_draft.dart';
import 'package:deensathi/features/admin/domain/entities/prayer_preview.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/repositories/prayer_draft_repository.dart';
import 'package:deensathi/features/admin/presentation/controllers/moderation_controllers.dart';
import 'package:deensathi/features/admin/presentation/controllers/staff_controller.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_calculation_settings.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_location.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final prayerBoardProvider = FutureProvider.autoDispose<PrayerBoard>(
  (ref) async =>
      (await ref.watch(prayerDraftRepositoryProvider).board()).getOrThrow(),
  retry: (_, _) => null,
);

/// The app's own calculation for one day, without corrections.
final prayerPreviewProvider = FutureProvider.autoDispose
    .family<PrayerPreview?, ({String districtId, DateTime date})>((
      ref,
      day,
    ) async {
      final district = ref.watch(districtsProvider).byId(day.districtId);
      if (district == null) return null;
      final calculate = ref.watch(prayerCalculatorProvider);
      final result = await calculate(
        PrayerLocation(
          latitude: district.latitude,
          longitude: district.longitude,
        ),
        const PrayerCalculationSettings.bangladesh(),
      ).scheduleFor(day.date);
      return PrayerPreview.of(result.getOrThrow());
    }, retry: (_, _) => null);

class PrayerEdit {
  const PrayerEdit({this.values, this.isBusy = false});

  /// Changed on screen but not sent yet; null when nothing was touched.
  final PrayerValues? values;
  final bool isBusy;
}

/// What the owner is changing, shared by the list and the district page.
class PrayerDraftController extends Notifier<PrayerEdit> {
  @override
  PrayerEdit build() => const PrayerEdit();

  void edit(PrayerValues values) => state = PrayerEdit(values: values);
  void discard() => state = const PrayerEdit();

  Future<Result<void>?> submit(PrayerValues values) =>
      _run((repo, by) => repo.submit(by, values));

  Future<Result<void>?> withdraw(PrayerDraft draft) =>
      _run((repo, by) => repo.withdraw(by, draft));

  Future<Result<void>?> decide(PrayerDraft draft, {required bool approved}) =>
      _run((repo, by) => repo.decide(by, draft, approved: approved));

  /// Null when another action is still running.
  Future<Result<void>?> _run(
    Future<Result<void>> Function(PrayerDraftRepository, Staff by) action,
  ) async {
    if (state.isBusy) return null;
    final by = ref.read(staffProvider).value;
    if (by == null) return const Err(AppFailure(FailureType.unauthorized));
    final values = state.values;
    state = PrayerEdit(values: values, isBusy: true);
    final result = await action(ref.read(prayerDraftRepositoryProvider), by);
    if (!ref.mounted) return result;
    // A refused change stays on screen, to try again.
    state = PrayerEdit(values: result is Ok ? null : values);
    ref
      ..invalidate(prayerBoardProvider)
      ..invalidate(auditLogProvider);
    return result;
  }
}

final prayerDraftControllerProvider =
    NotifierProvider.autoDispose<PrayerDraftController, PrayerEdit>(
      PrayerDraftController.new,
    );
