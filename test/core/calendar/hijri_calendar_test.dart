import 'package:deensathi/core/calendar/hijri_calendar.dart';
import 'package:deensathi/core/calendar/hijri_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Calculated: 1 Ramadan 1448 on 9 February 2027.
  HijriCalendar announced(int? day) => HijriCalendar(
    dayOffset: -1,
    announcedStart: day == null ? null : DateTime(2027, 2, day),
  );
  HijriDate on(HijriCalendar c, int month, int day) =>
      c.dateOf(DateTime(2027, month, day));

  test('without an announcement it is the calculated calendar', () {
    for (final c in [announced(null), announced(9)]) {
      for (var i = 0; i < 354; i++) {
        final date = DateTime(2026, 7, 1 + i);
        expect(c.dateOf(date), HijriDate.fromGregorian(date, dayOffset: -1));
      }
    }
  });

  test('a day early: the days before and after Ramadan move too', () {
    final c = announced(8);
    expect(on(c, 2, 7), const HijriDate(1448, 8, 29));
    expect(on(c, 2, 8), const HijriDate(1448, 9, 1));
    expect(on(c, 3, 9), const HijriDate(1448, 9, 30));
    expect(on(c, 3, 10), const HijriDate(1448, 10, 1));
  });

  test("a day late: Sha'ban gets its 30th day", () {
    final c = announced(10);
    expect(on(c, 2, 8), const HijriDate(1448, 8, 29));
    expect(on(c, 2, 9), const HijriDate(1448, 8, 30));
    expect(on(c, 2, 10), const HijriDate(1448, 9, 1));
    expect(on(c, 3, 11), const HijriDate(1448, 9, 30));
    expect(on(c, 3, 12), const HijriDate(1448, 10, 1));
  });

  test('around any accepted start, every day follows the one before', () {
    for (var start = 6; start <= 12; start++) {
      final c = announced(start);
      var before = on(c, 1, 1);
      for (var i = 1; i < 120; i++) {
        final date = DateTime(2027, 1, 1 + i);
        final now = c.dateOf(date);
        final isNextDay =
            now.month == before.month && now.day == before.day + 1;
        final isNextMonth =
            now.month == before.month + 1 && now.day == 1 && before.day >= 29;
        expect(isNextDay || isNextMonth, isTrue, reason: '$start: $date $now');
        before = now;
      }
    }
  });

  test('the date and the Ramadan day agree; a late 30th fast stays', () {
    for (var start = 6; start <= 12; start++) {
      final c = announced(start);
      for (var i = 0; i < 80; i++) {
        final date = DateTime(2027, 1, 10 + i);
        final day = c.currentOrNextRamadan(date).dayNumberOf(date);
        final hijri = c.dateOf(date);
        expect(hijri.isRamadan ? hijri.day : null, day, reason: '$start $date');
      }
    }
  });

  test('after Ramadan the next one is calculated again', () {
    final next = announced(8).currentOrNextRamadan(DateTime(2027, 3, 10));
    expect(next.hijriYear, 1449);
    expect(next.start, DateTime(2028, 1, 29));
  });

  test('an announcement that is too far away changes nothing', () {
    expect(on(announced(20), 2, 9), const HijriDate(1448, 9, 1));
  });
}
