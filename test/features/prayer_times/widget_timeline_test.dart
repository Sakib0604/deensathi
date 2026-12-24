import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:deensathi/features/prayer_times/domain/entities/widget_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

PrayerSchedule _day(int d) {
  DateTime at(int h, [int m = 0]) => DateTime(2027, 2, d, h, m);
  return PrayerSchedule(
    date: DateTime(2027, 2, d),
    times: {
      Prayer.fajr: at(5),
      Prayer.sunrise: at(6, 30),
      Prayer.dhuhr: at(12),
      Prayer.asr: at(16),
      Prayer.maghrib: at(18),
      Prayer.isha: at(19, 15),
    },
    sehriEnd: at(5),
    iftar: at(18),
  );
}

void main() {
  List<WidgetStep> build(DateTime now, {bool ramadan = true}) =>
      WidgetTimeline.build(
        days: [_day(9), _day(10), _day(11)],
        isFastingDay: (_) => ramadan,
        now: now,
      );

  test('a step ends at each prayer and at midnight', () {
    final steps = build(DateTime(2027, 2, 9));
    expect(steps.take(6).map((s) => s.until), [
      DateTime(2027, 2, 9, 5),
      DateTime(2027, 2, 9, 12),
      DateTime(2027, 2, 9, 16),
      DateTime(2027, 2, 9, 18),
      DateTime(2027, 2, 9, 19, 15),
      DateTime(2027, 2, 10),
    ]);
    expect(steps, hasLength(12), reason: 'the last day is only "tomorrow"');
  });

  test('steps already over are left out', () {
    final steps = build(DateTime(2027, 2, 9, 16));
    expect(steps.first.until, DateTime(2027, 2, 9, 18));
    expect(steps.first.nextPrayer, Prayer.maghrib);
  });

  test('Ramadan: counts to Sehri end, then Iftar, then the next Sehri', () {
    final steps = build(DateTime(2027, 2, 9));
    expect(steps[0].fastingEvent, FastingEvent.sehriEnd);
    expect(steps[1].fastingEvent, FastingEvent.iftar);
    expect(steps[1].target, DateTime(2027, 2, 9, 18));
    expect(steps[4].fastingEvent, FastingEvent.sehriEnd);
    expect(steps[4].target, DateTime(2027, 2, 10, 5));
    expect(steps[4].fastingDay.date, DateTime(2027, 2, 10));
  });

  test('other months: counts to the next prayer', () {
    final steps = build(DateTime(2027, 2, 9), ramadan: false);
    expect(steps[1].fastingEvent, isNull);
    expect(steps[1].target, DateTime(2027, 2, 9, 12));
    expect(steps[1].highlighted, Prayer.dhuhr);
  });

  test('after Isha: next is tomorrow Fajr and nothing is marked', () {
    final late = build(DateTime(2027, 2, 9, 20), ramadan: false).first;
    expect(late.highlighted, isNull);
    expect(late.nextPrayer, Prayer.fajr);
    expect(late.target, DateTime(2027, 2, 10, 5));
    expect(late.until, DateTime(2027, 2, 10));
  });
}
