import 'package:deensathi/core/calendar/hijri_date.dart';
import 'package:deensathi/core/calendar/ramadan_period.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/utils/clock_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Today's date (midnight). Changes once a day, so screens that depend on
/// the date rebuild at midnight without rebuilding every second.
final todayProvider = Provider<DateTime>((ref) {
  return ref.watch(
    clockProvider.select((clock) {
      final now = clock.value ?? DateTime.now();
      return DateTime(now.year, now.month, now.day);
    }),
  );
});

/// Day shift from the tabular Hijri calendar to Bangladesh's sighting
/// (Remote Config `hijri_offset_bd`, default −1; see HijriDate).
final hijriDayOffsetProvider = Provider<int>(
  (ref) => ref.watch(featureFlagsProvider.select((f) => f.hijriOffsetBd)),
);

final todayHijriProvider = Provider<HijriDate>(
  (ref) => HijriDate.fromGregorian(
    ref.watch(todayProvider),
    dayOffset: ref.watch(hijriDayOffsetProvider),
  ),
);

/// The Ramadan the timetable shows: this one, or the next once it is over.
/// An announced start (Remote Config `ramadan_start_bd`) replaces the
/// calculated one only when it is within [maxStartShiftDays] of it, so a typo
/// can't move Ramadan by weeks.
final ramadanPeriodProvider = Provider<RamadanPeriod>((ref) {
  final calculated = RamadanPeriod.currentOrNext(
    ref.watch(todayProvider),
    dayOffset: ref.watch(hijriDayOffsetProvider),
  );
  final announced = ref.watch(
    featureFlagsProvider.select((f) => f.ramadanStartBd),
  );
  return calculated.withAnnouncedStart(announced);
});
