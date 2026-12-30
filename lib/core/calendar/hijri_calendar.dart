import 'package:deensathi/core/calendar/hijri_date.dart';
import 'package:deensathi/core/calendar/ramadan_period.dart';

/// One country's Hijri calendar: the tabular one, moved by [dayOffset], and
/// by the announced start of Ramadan once there is one. Everything that
/// shows a Hijri date or a Ramadan day asks here, so they always agree.
class HijriCalendar {
  const HijriCalendar({required this.dayOffset, this.announcedStart});

  final int dayOffset;

  /// Counts only within [RamadanPeriod.maxStartShiftDays] of the calculated
  /// start, so a typo can't move Ramadan by weeks.
  final DateTime? announcedStart;

  /// This Ramadan, or the next one once its 30 days are over.
  RamadanPeriod currentOrNextRamadan(DateTime today) {
    final year = _yearOf(today);
    final thisYear = _ramadanOf(year);
    final day = DateTime(today.year, today.month, today.day);
    return day.isAfter(thisYear.end) ? _ramadanOf(year + 1) : thisYear;
  }

  HijriDate dateOf(DateTime date) {
    final year = _yearOf(date);
    final start = _ramadanOf(year).start;
    final calculated = RamadanPeriod.forYear(year, dayOffset: dayOffset).start;
    // Days the announcement moved Ramadan; positive is later.
    final moved = _utc(start).difference(_utc(calculated)).inDays;

    // Ramadan and the months after it count from the real start.
    if (!DateTime(date.year, date.month, date.day).isBefore(start)) {
      return HijriDate.fromGregorian(date, dayOffset: dayOffset - moved);
    }
    // Before it, Sha'ban has 29 days, or 30 when Ramadan came a day later.
    final shift = moved > 1 ? moved - 1 : (moved < 0 ? moved : 0);
    final hijri = HijriDate.fromGregorian(date, dayOffset: dayOffset - shift);
    return hijri.isRamadan ? HijriDate(year, HijriDate.ramadan - 1, 30) : hijri;
  }

  int _yearOf(DateTime date) =>
      HijriDate.fromGregorian(date, dayOffset: dayOffset).year;

  RamadanPeriod _ramadanOf(int year) => RamadanPeriod.forYear(
    year,
    dayOffset: dayOffset,
  ).withAnnouncedStart(announcedStart);

  static DateTime _utc(DateTime d) => DateTime.utc(d.year, d.month, d.day);
}
