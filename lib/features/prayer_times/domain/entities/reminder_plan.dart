import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';

enum ReminderKind { sehri, iftar, prayer }

/// Which reminders the user wants. Sehri and Iftar come only on fasting
/// days; prayer reminders every day at the start of each of the five
/// prayers (never sunrise).
class ReminderSettings {
  const ReminderSettings({
    this.sehri = true,
    this.iftar = true,
    this.prayers = false,
  });

  static const Duration sehriLead = Duration(minutes: 30);
  static const Duration iftarLead = Duration(minutes: 10);

  final bool sehri;
  final bool iftar;
  final bool prayers;

  bool get any => sehri || iftar || prayers;

  ReminderSettings copyWith({bool? sehri, bool? iftar, bool? prayers}) =>
      ReminderSettings(
        sehri: sehri ?? this.sehri,
        iftar: iftar ?? this.iftar,
        prayers: prayers ?? this.prayers,
      );

  @override
  bool operator ==(Object other) =>
      other is ReminderSettings &&
      other.sehri == sehri &&
      other.iftar == iftar &&
      other.prayers == prayers;

  @override
  int get hashCode => Object.hash(sehri, iftar, prayers);
}

/// One notification to schedule. [eventAt] is the moment it is about
/// (Sehri end, Iftar, the prayer); [at] is when it fires.
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.kind,
    required this.at,
    required this.eventAt,
    this.prayer,
  });

  final int id;
  final ReminderKind kind;
  final DateTime at;
  final DateTime eventAt;

  /// Set for [ReminderKind.prayer].
  final Prayer? prayer;
}

/// Turns prayer schedules into the reminders to schedule on the device.
abstract final class ReminderPlanner {
  /// Days of schedules to plan from (today included). The app re-plans
  /// every time it opens, so this only matters if it stays closed.
  static const int daysAhead = 10;

  static const List<Prayer> _prayers = [
    Prayer.fajr,
    Prayer.dhuhr,
    Prayer.asr,
    Prayer.maghrib,
    Prayer.isha,
  ];

  /// The soonest [maxCount] reminders after [now], in time order.
  static List<PlannedReminder> plan({
    required List<PrayerSchedule> days,
    required bool Function(DateTime date) isFastingDay,
    required ReminderSettings settings,
    required DateTime now,
    required int maxCount,
  }) {
    final out = <PlannedReminder>[];
    for (final day in days) {
      final fasting = isFastingDay(day.date);
      if (fasting && settings.sehri) {
        out.add(
          PlannedReminder(
            id: idFor(day.date, 0),
            kind: ReminderKind.sehri,
            at: day.sehriEnd.subtract(ReminderSettings.sehriLead),
            eventAt: day.sehriEnd,
          ),
        );
      }
      if (fasting && settings.iftar) {
        out.add(
          PlannedReminder(
            id: idFor(day.date, 1),
            kind: ReminderKind.iftar,
            at: day.iftar.subtract(ReminderSettings.iftarLead),
            eventAt: day.iftar,
          ),
        );
      }
      if (settings.prayers) {
        for (final (i, prayer) in _prayers.indexed) {
          final at = day.times[prayer];
          if (at == null) continue;
          out.add(
            PlannedReminder(
              id: idFor(day.date, 2 + i),
              kind: ReminderKind.prayer,
              at: at,
              eventAt: at,
              prayer: prayer,
            ),
          );
        }
      }
    }
    final upcoming = out.where((r) => r.at.isAfter(now)).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    return upcoming.take(maxCount).toList(growable: false);
  }

  /// Stable per date and slot (0 Sehri, 1 Iftar, 2–6 prayers), so a
  /// re-plan replaces the same notification instead of adding another.
  static int idFor(DateTime date, int slot) {
    final days = DateTime.utc(
      date.year,
      date.month,
      date.day,
    ).difference(DateTime.utc(2026)).inDays;
    return days * 10 + slot;
  }
}
