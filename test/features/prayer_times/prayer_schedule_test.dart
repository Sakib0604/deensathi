import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DateTime at(int h, int m) => DateTime(2027, 2, 8, h, m);

  final schedule = PrayerSchedule(
    date: at(0, 0),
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

  test('counts down to Sehri end before dawn', () {
    expect(schedule.nextFastingEvent(at(3, 30))?.event, FastingEvent.sehriEnd);
  });

  test('counts down to Iftar during the fast', () {
    expect(schedule.nextFastingEvent(at(15, 35))?.event, FastingEvent.iftar);
  });

  test('has no fasting event after Iftar', () {
    expect(schedule.nextFastingEvent(at(18, 0)), isNull);
  });

  test('next prayer skips sunrise', () {
    expect(schedule.nextPrayer(at(6, 0)), Prayer.dhuhr);
    expect(schedule.nextPrayer(at(20, 0)), isNull);
  });
}
