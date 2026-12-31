import 'package:deensathi/core/calendar/hijri_calendar.dart';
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

/// Bangladesh's calendar: `hijri_offset_bd` (default −1; see HijriDate) and
/// the announced `ramadan_start_bd` from Remote Config.
final hijriCalendarProvider = Provider<HijriCalendar>((ref) {
  final (offset, start) = ref.watch(
    featureFlagsProvider.select((f) => (f.hijriOffsetBd, f.ramadanStartBd)),
  );
  return HijriCalendar(dayOffset: offset, announcedStart: start);
});

final todayHijriProvider = Provider<HijriDate>(
  (ref) => ref.watch(hijriCalendarProvider).dateOf(ref.watch(todayProvider)),
);

/// The Ramadan the timetable shows: this one, or the next once it is over.
final ramadanPeriodProvider = Provider<RamadanPeriod>(
  (ref) => ref
      .watch(hijriCalendarProvider)
      .currentOrNextRamadan(ref.watch(todayProvider)),
);
