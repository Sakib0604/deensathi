import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/features/prayer_times/data/repositories/adhan_prayer_times_repository.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_calculation_settings.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_location.dart';
import 'package:deensathi/features/prayer_times/domain/repositories/prayer_times_repository.dart';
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

/// Method, madhab and per-prayer minute offsets.
// TODO(week2): apply district_offsets from Remote Config via FeatureFlags,
// and the user's overrides from Prayer-time settings.
final prayerCalculationSettingsProvider = Provider<PrayerCalculationSettings>(
  (ref) => const PrayerCalculationSettings.bangladesh(),
);

/// The single place that chooses which implementation the app uses.
final prayerTimesRepositoryProvider = Provider<PrayerTimesRepository>(
  (ref) => AdhanPrayerTimesRepository(
    location: ref.watch(prayerLocationProvider),
    settings: ref.watch(prayerCalculationSettingsProvider),
  ),
);
