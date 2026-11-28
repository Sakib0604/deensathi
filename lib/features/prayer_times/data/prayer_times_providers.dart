import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/core/settings/settings_providers.dart';

import 'package:deensathi/features/prayer_times/data/repositories/adhan_prayer_times_repository.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_calculation_settings.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_location.dart';
import 'package:deensathi/features/prayer_times/domain/repositories/prayer_times_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


/// District used before the user picks one (and if a saved id is unknown).
const String defaultDistrictId = 'dhaka';

/// The location prayer times are calculated for: the chosen district.
// TODO(week1): GPS location once a location package is approved.
final prayerLocationProvider = Provider<PrayerLocation>((ref) {
  final districts = ref.watch(districtsProvider);
  final chosen = ref.watch(appSettingsProvider.select((s) => s.districtId));
  final district = districts.byId(chosen) ?? districts.byId(defaultDistrictId);
  if (district == null) return _dhakaFallback;
  return PrayerLocation(
    latitude: district.latitude,
    longitude: district.longitude,
  );
});

/// Only if the bundled district list failed to load.
const _dhakaFallback = PrayerLocation(latitude: 23.7115, longitude: 90.4111);

/// Dhaka, used until onboarding saves the user's district or GPS location.
const _dhaka = PrayerLocation(latitude: 23.8103, longitude: 90.4125);

/// The location prayer times are calculated for.
// TODO(week1): read the location saved by onboarding (district JSON / GPS).
final prayerLocationProvider = Provider<PrayerLocation>((ref) => _dhaka);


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
