import 'package:deensathi/core/calendar/hijri_date.dart';
import 'package:deensathi/core/calendar/ramadan_period.dart';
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

/// Day shift from the tabular Hijri calendar to Bangladesh's sighting.
// TODO(week2): read hijri_offset_<country> through FeatureFlags/Remote Config;
// this is the safe built-in default (see HijriDate).
final hijriDayOffsetProvider = Provider<int>((ref) => -1);

final todayHijriProvider = Provider<HijriDate>(
  (ref) => HijriDate.fromGregorian(
    ref.watch(todayProvider),
    dayOffset: ref.watch(hijriDayOffsetProvider),
  ),
);

/// The Ramadan the timetable shows: this one, or the next once it is over.
// TODO(week2): ramadan_start_<country> from Remote Config overrides start.
final ramadanPeriodProvider = Provider<RamadanPeriod>(
  (ref) => RamadanPeriod.currentOrNext(
    ref.watch(todayProvider),
    dayOffset: ref.watch(hijriDayOffsetProvider),
  ),
);
