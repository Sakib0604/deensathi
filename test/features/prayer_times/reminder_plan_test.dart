import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:deensathi/features/prayer_times/domain/entities/reminder_plan.dart';
import 'package:flutter_test/flutter_test.dart';

PrayerSchedule _day(DateTime d) {
  DateTime at(int h, int m) => DateTime(d.year, d.month, d.day, h, m);
  return PrayerSchedule(
    date: d,
    times: {
      Prayer.fajr: at(5, 8),
      Prayer.sunrise: at(6, 24),
      Prayer.dhuhr: at(12, 14),
      Prayer.asr: at(16, 15),
      Prayer.maghrib: at(17, 51),
      Prayer.isha: at(19, 8),
    },
    sehriEnd: at(5, 8),
    iftar: at(17, 51),
  );
}

void main() {
  final ramadan1 = DateTime(2027, 2, 9);
  final days = [
    for (var i = -1; i < 3; i++) _day(DateTime(2027, 2, 9 + i)),
  ]; // 8 Feb (not fasting) … 11 Feb
  bool fasting(DateTime d) => !d.isBefore(ramadan1);

  List<PlannedReminder> plan(
    ReminderSettings settings, {
    DateTime? now,
    int max = 100,
  }) => ReminderPlanner.plan(
    days: days,
    isFastingDay: fasting,
    settings: settings,
    now: now ?? DateTime(2027, 2, 8),
    maxCount: max,
  );

  test('Sehri 30 min before it ends and Iftar 10 min before, fasting days '
      'only', () {
    final out = plan(const ReminderSettings());
    expect(out, hasLength(6)); // 3 fasting days × 2
    expect(out.first.kind, ReminderKind.sehri);
    expect(out.first.at, DateTime(2027, 2, 9, 4, 38));
    expect(out.first.eventAt, DateTime(2027, 2, 9, 5, 8));
    expect(out[1].kind, ReminderKind.iftar);
    expect(out[1].at, DateTime(2027, 2, 9, 17, 41));
  });

  test('prayer reminders: five a day at the start time, never sunrise', () {
    final out = plan(
      const ReminderSettings(sehri: false, iftar: false, prayers: true),
    );
    expect(out, hasLength(4 * 5));
    expect(out.map((r) => r.prayer), isNot(contains(Prayer.sunrise)));
    expect(out.first.prayer, Prayer.fajr);
    expect(out.first.at, DateTime(2027, 2, 8, 5, 8));
  });

  test('only future reminders, soonest first, capped', () {
    final out = plan(
      const ReminderSettings(prayers: true),
      now: DateTime(2027, 2, 9, 12),
      max: 5,
    );
    expect(out, hasLength(5));
    expect(out.first.prayer, Prayer.dhuhr);
    for (var i = 1; i < out.length; i++) {
      expect(out[i].at.isAfter(out[i - 1].at), isTrue);
    }
    expect(out.every((r) => r.at.isAfter(DateTime(2027, 2, 9, 12))), isTrue);
  });

  test('nothing when everything is off', () {
    expect(plan(const ReminderSettings(sehri: false, iftar: false)), isEmpty);
  });

  test('ids are unique and stable per date and slot', () {
    final out = plan(const ReminderSettings(prayers: true));
    expect(out.map((r) => r.id).toSet(), hasLength(out.length));
    expect(
      ReminderPlanner.idFor(DateTime(2027, 2, 9, 23), 0),
      ReminderPlanner.idFor(DateTime(2027, 2, 9), 0),
    );
    expect(ReminderPlanner.idFor(DateTime(2027, 2, 9), 6), lessThan(1 << 31));
  });
}
