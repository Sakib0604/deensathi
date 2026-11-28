import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

PrayerSchedule _day(int d) {
  DateTime at(int h, int m) => DateTime(2027, 2, d, h, m);
  return PrayerSchedule(
    date: DateTime(2027, 2, d),
    sehriEnd: at(5, 8),
    iftar: at(17, 49),
    times: {
      Prayer.fajr: at(5, 8),
      Prayer.sunrise: at(6, 34),
      Prayer.dhuhr: at(12, 14),
      Prayer.asr: at(16, 9),
      Prayer.maghrib: at(17, 49),
      Prayer.isha: at(19, 3),
    },
  );
}

void main() {
  final days = DaySchedules(today: _day(10), tomorrow: _day(11));

  test('after Iftar the countdown moves to tomorrow\'s Sehri', () {
    final next = days.nextFastingEvent(DateTime(2027, 2, 10, 20));
    expect(next.event, FastingEvent.sehriEnd);
    expect(next.at, DateTime(2027, 2, 11, 5, 8));
    expect(days.fastingDay(DateTime(2027, 2, 10, 20)).date.day, 11);
  });

  test('before Iftar it stays on today', () {
    final next = days.nextFastingEvent(DateTime(2027, 2, 10, 15));
    expect(next.event, FastingEvent.iftar);
    expect(days.fastingDay(DateTime(2027, 2, 10, 15)).date.day, 10);
  });

  test('after Isha the next prayer is tomorrow\'s Fajr', () {
    final next = days.nextPrayer(DateTime(2027, 2, 10, 22));
    expect(next.prayer, Prayer.fajr);
    expect(next.at, DateTime(2027, 2, 11, 5, 8));
    expect(days.nextPrayer(DateTime(2027, 2, 10, 13)).prayer, Prayer.asr);
  });
}
