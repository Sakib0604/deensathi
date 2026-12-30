import 'package:deensathi/core/calendar/last_ten_nights.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  int? at(int? day, int hour) => LastTenNights.tonight(
    ramadanDay: day,
    now: DateTime(2027, 3, 1, hour),
    fajr: DateTime(2027, 3, 1, 5),
    maghrib: DateTime(2027, 3, 1, 18),
  );

  test('starts at Maghrib on the 20th fast', () {
    expect(at(20, 3), isNull);
    expect(at(20, 17), isNull);
    expect(at(20, 18), 21);
  });

  test('a night lasts until Fajr; the day then shows the coming night', () {
    expect(at(21, 4), 21);
    expect(at(21, 5), 22);
    expect(at(21, 19), 22);
  });

  test('ends at Fajr on the 30th', () {
    expect(at(29, 19), 30);
    expect(at(30, 4), 30);
    expect(at(30, 12), isNull);
    expect(at(30, 19), isNull);
  });

  test('off outside Ramadan and in its first 19 days', () {
    expect(at(null, 19), isNull);
    expect(at(19, 19), isNull);
  });
}
