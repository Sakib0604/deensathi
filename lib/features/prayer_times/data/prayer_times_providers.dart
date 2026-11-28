import 'package:deensathi/features/prayer_times/data/repositories/placeholder_prayer_times_repository.dart';
import 'package:deensathi/features/prayer_times/domain/repositories/prayer_times_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The single place that chooses which implementation the app uses.
/// Swapping the placeholder for the real calculator is a one-line change here.
final prayerTimesRepositoryProvider = Provider<PrayerTimesRepository>(
  (ref) => PlaceholderPrayerTimesRepository(),
);
