import 'package:deensathi/features/prayer_times/data/repositories/adhan_prayer_times_repository.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_calculation_settings.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_location.dart';
import 'package:deensathi/features/prayer_times/domain/repositories/prayer_times_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
