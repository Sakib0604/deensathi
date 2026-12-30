import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';

/// What the home-screen widget shows from the previous step until [until].
class WidgetStep {
  const WidgetStep({
    required this.until,
    required this.day,
    required this.fastingDay,
    required this.nextPrayer,
    required this.nextPrayerAt,
    this.highlighted,
    this.fastingEvent,
    this.fastingEventAt,
  });

  /// The moment the next step takes over: a prayer, Sehri end, Iftar or
  /// midnight.
  final DateTime until;

  /// The civil day whose prayers are listed.
  final PrayerSchedule day;

  /// The day whose Iftar matters now (tomorrow after Iftar).
  final PrayerSchedule fastingDay;

  final Prayer nextPrayer;
  final DateTime nextPrayerAt;

  /// The prayer to mark in [day]'s list; null after Isha.
  final Prayer? highlighted;

  /// Set in Ramadan only, when the countdown is to Sehri end or Iftar.
  final FastingEvent? fastingEvent;
  final DateTime? fastingEventAt;

  /// What the countdown counts to: the same rule as the Home card.
  DateTime get target => fastingEventAt ?? nextPrayerAt;
}

/// Works out every change the home-screen widget goes through in the coming
/// days, so the phone can keep it right without opening the app.
abstract final class WidgetTimeline {
  /// Days prepared ahead (today included). The app prepares them again each
  /// time it opens; after that the widget asks to open the app.
  static const int daysAhead = 30;

  static const List<Prayer> prayers = [
    Prayer.fajr,
    Prayer.dhuhr,
    Prayer.asr,
    Prayer.maghrib,
    Prayer.isha,
  ];

  /// Steps for [days] (consecutive), except the last day, which is only
  /// needed for "tomorrow". Steps already over at [now] are left out.
  static List<WidgetStep> build({
    required List<PrayerSchedule> days,
    required bool Function(DateTime date) isFastingDay,
    required DateTime now,
  }) {
    final steps = <WidgetStep>[];
    for (var i = 0; i + 1 < days.length; i++) {
      final schedules = DaySchedules(today: days[i], tomorrow: days[i + 1]);
      final date = days[i].date;
      final midnight = DateTime(date.year, date.month, date.day);
      final nextMidnight = DateTime(date.year, date.month, date.day + 1);
      final fasting = isFastingDay(date);
      final changes =
          <DateTime>{
                for (final prayer in prayers) ?days[i].times[prayer],
                if (fasting) ...[days[i].sehriEnd, days[i].iftar],
              }
              .where((t) => t.isAfter(midnight) && t.isBefore(nextMidnight))
              .toList()
            ..sort();

      var from = midnight;
      for (final until in [...changes, nextMidnight]) {
        if (until.isAfter(now)) {
          steps.add(
            _step(schedules, from: from, until: until, ramadan: fasting),
          );
        }
        from = until;
      }
    }
    return steps;
  }

  static WidgetStep _step(
    DaySchedules schedules, {
    required DateTime from,
    required DateTime until,
    required bool ramadan,
  }) {
    final next = schedules.nextPrayer(from);
    final fast = ramadan ? schedules.nextFastingEvent(from) : null;
    return WidgetStep(
      until: until,
      day: schedules.today,
      fastingDay: schedules.fastingDay(from),
      nextPrayer: next.prayer,
      nextPrayerAt: next.at,
      highlighted: schedules.today.nextPrayer(from),
      fastingEvent: fast?.event,
      fastingEventAt: fast?.at,
    );
  }
}
