import 'package:deensathi/core/calendar/hijri_date.dart';

/// The 30 civil days of one Ramadan, as the timetable shows them.
class RamadanPeriod {
  const RamadanPeriod({required this.hijriYear, required this.start});

  /// The current Ramadan, or the next one once this year's has ended.
  factory RamadanPeriod.currentOrNext(
    DateTime today, {
    required int dayOffset,
  }) {
    final hijri = HijriDate.fromGregorian(today, dayOffset: dayOffset);
    final thisYear = RamadanPeriod.forYear(hijri.year, dayOffset: dayOffset);
    final day = _dateOnly(today);
    return day.isAfter(thisYear.end)
        ? RamadanPeriod.forYear(hijri.year + 1, dayOffset: dayOffset)
        : thisYear;
  }

  factory RamadanPeriod.forYear(int hijriYear, {required int dayOffset}) =>
      RamadanPeriod(
        hijriYear: hijriYear,
        start: HijriDate(
          hijriYear,
          HijriDate.ramadan,
          1,
        ).toGregorian(dayOffset: dayOffset),
      );

  static const int days = 30;

  final int hijriYear;

  /// 1 Ramadan (local date, midnight).
  final DateTime start;

  /// The 30th day (it may not be fasted if the moon is sighted after 29).
  DateTime get end => dateOfDay(days);

  /// 1-based day; DST-safe because it adds calendar days, not hours.
  DateTime dateOfDay(int day) =>
      DateTime(start.year, start.month, start.day + day - 1);

  List<DateTime> get dates => [for (var d = 1; d <= days; d++) dateOfDay(d)];

  /// The Ramadan day number of [date], or null outside this Ramadan.
  int? dayNumberOf(DateTime date) {
    final day = _dateOnly(date);
    for (var d = 1; d <= days; d++) {
      if (dateOfDay(d) == day) return d;
    }
    return null;
  }

  /// Largest difference accepted between an announced and a calculated
  /// start.
  static const int maxStartShiftDays = 3;

  /// This Ramadan starting on [announced] instead, if it is a plausible
  /// correction; otherwise unchanged.
  RamadanPeriod withAnnouncedStart(DateTime? announced) {
    if (announced == null) return this;
    final day = _dateOnly(announced);
    final shift = DateTime.utc(
      day.year,
      day.month,
      day.day,
    ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
    if (shift.abs() > maxStartShiftDays) return this;
    return RamadanPeriod(hijriYear: hijriYear, start: day);
  }

  /// Ashra (ten-day part) 0, 1 or 2 for a 1-based day.
  static int ashraOf(int day) => ((day - 1) ~/ 10).clamp(0, 2);

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}
