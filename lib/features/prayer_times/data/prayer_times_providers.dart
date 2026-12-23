import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/features/prayer_times/data/repositories/adhan_prayer_times_repository.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_calculation_settings.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_location.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_user_settings.dart';
import 'package:deensathi/features/prayer_times/domain/entities/reminder_plan.dart';
import 'package:deensathi/features/prayer_times/domain/repositories/prayer_times_repository.dart';
import 'package:deensathi/features/prayer_times/domain/repositories/prayer_user_settings_repository.dart';
import 'package:deensathi/features/prayer_times/domain/repositories/reminder_settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The location prayer times are calculated for: the chosen district
/// (picked from the list or found by GPS during onboarding).
final prayerLocationProvider = Provider<PrayerLocation>((ref) {
  final district = ref.watch(selectedDistrictProvider);
  if (district == null) return _dhakaFallback;
  return PrayerLocation(
    latitude: district.latitude,
    longitude: district.longitude,
  );
});

/// Only if the bundled district list failed to load.
const _dhakaFallback = PrayerLocation(latitude: 23.7115, longitude: 90.4111);

/// Set in `bootstrap()` once shared_preferences is ready.
final prayerUserSettingsRepositoryProvider =
    Provider<PrayerUserSettingsRepository>(
      (ref) => throw UnimplementedError(
        'prayerUserSettingsRepositoryProvider is set in bootstrap()',
      ),
    );

/// The user's own method, madhab and minute adjustments.
class PrayerUserSettingsNotifier extends Notifier<PrayerUserSettings> {
  @override
  PrayerUserSettings build() => ref
      .watch(prayerUserSettingsRepositoryProvider)
      .read()
      .fold(onOk: (s) => s, onErr: (_) => const PrayerUserSettings());

  Future<void> setMethod(CalculationMethodType method) =>
      _save(state.withMethod(method));

  Future<void> setMadhab(AsrMadhab madhab) => _save(state.withMadhab(madhab));

  Future<void> adjust(Prayer prayer, int delta) =>
      _save(state.adjust(prayer, delta));

  Future<void> _save(PrayerUserSettings next) async {
    state = next;
    await ref.read(prayerUserSettingsRepositoryProvider).save(next);
  }
}

final prayerUserSettingsProvider =
    NotifierProvider<PrayerUserSettingsNotifier, PrayerUserSettings>(
      PrayerUserSettingsNotifier.new,
    );

/// Minute offsets for the chosen district from Remote Config
/// (`district_offsets`, Islamic Foundation calibration), never hard-coded.
final districtCalibrationProvider = Provider<Map<Prayer, int>>((ref) {
  final districtId = ref.watch(selectedDistrictProvider.select((d) => d?.id));
  final offsets = ref.watch(
    featureFlagsProvider.select((f) => f.offsetsFor(districtId)),
  );
  final byName = Prayer.values.asNameMap();
  return {for (final entry in offsets.entries) byName[entry.key]!: entry.value};
});

/// Final settings: Bangladesh defaults + district calibration + the user's
/// own choices.
final prayerCalculationSettingsProvider = Provider<PrayerCalculationSettings>(
  (ref) => ref
      .watch(prayerUserSettingsProvider)
      .applyTo(
        const PrayerCalculationSettings.bangladesh().copyWith(
          adjustmentMinutes: ref.watch(districtCalibrationProvider),
        ),
      ),
);

/// The single place that chooses which implementation the app uses.
final prayerTimesRepositoryProvider = Provider<PrayerTimesRepository>(
  (ref) => AdhanPrayerTimesRepository(
    location: ref.watch(prayerLocationProvider),
    settings: ref.watch(prayerCalculationSettingsProvider),
  ),
);

/// Set in `bootstrap()` once shared_preferences is ready.
final reminderSettingsRepositoryProvider = Provider<ReminderSettingsRepository>(
  (ref) => throw UnimplementedError(
    'reminderSettingsRepositoryProvider is set in bootstrap()',
  ),
);

/// Which reminders the user wants (Sehri, Iftar, prayer times).
class ReminderSettingsNotifier extends Notifier<ReminderSettings> {
  @override
  ReminderSettings build() => ref
      .watch(reminderSettingsRepositoryProvider)
      .read()
      .fold(onOk: (s) => s, onErr: (_) => const ReminderSettings());

  Future<void> set(ReminderSettings next) async {
    state = next;
    await ref.read(reminderSettingsRepositoryProvider).save(next);
  }
}

final reminderSettingsProvider =
    NotifierProvider<ReminderSettingsNotifier, ReminderSettings>(
      ReminderSettingsNotifier.new,
    );
