import 'package:deensathi/core/calendar/hijri_date.dart';
import 'package:deensathi/core/calendar/ramadan_period.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('tabular calendar (no offset)', () {
    test('matches reference dates', () {
      expect(
        HijriDate.fromGregorian(DateTime(2026, 2, 18)),
        const HijriDate(1447, 9, 1),
      );
      expect(
        HijriDate.fromGregorian(DateTime(2026, 2, 17)),
        const HijriDate(1447, 8, 29),
      );
      expect(
        HijriDate.fromGregorian(DateTime(2026, 3, 20)),
        const HijriDate(1447, 10, 1),
      );
      expect(
        HijriDate.fromGregorian(DateTime(2027, 2, 8)),
        const HijriDate(1448, 9, 1),
      );
      expect(
        HijriDate.fromGregorian(DateTime(2026, 11, 29)),
        const HijriDate(1448, 6, 18),
      );
    });

    test('round-trips every day for three years', () {
      var day = DateTime(2025, 1, 1);
      for (var i = 0; i < 365 * 3; i++) {
        final hijri = HijriDate.fromGregorian(day);
        expect(hijri.toGregorian(), day, reason: '$day → $hijri');
        expect(hijri.day, inInclusiveRange(1, 30));
        day = DateTime(day.year, day.month, day.day + 1);
      }
    });
  });

  group('Bangladesh offset −1', () {
    test('1 Ramadan 1447 is 19 Feb 2026 and Eid is 21 Mar 2026', () {
      expect(
        HijriDate.fromGregorian(DateTime(2026, 2, 19), dayOffset: -1),
        const HijriDate(1447, 9, 1),
      );
      expect(
        HijriDate.fromGregorian(DateTime(2026, 3, 21), dayOffset: -1),
        const HijriDate(1447, 10, 1),
      );
    });
  });

  group('RamadanPeriod', () {
    test('1448 starts on 9 Feb 2027 and runs 30 days', () {
      final period = RamadanPeriod.forYear(1448, dayOffset: -1);
      expect(period.start, DateTime(2027, 2, 9));
      expect(period.end, DateTime(2027, 3, 10));
      expect(period.dates, hasLength(30));
    });

    test('today before Ramadan shows the coming one', () {
      final period = RamadanPeriod.currentOrNext(
        DateTime(2026, 11, 29),
        dayOffset: -1,
      );
      expect(period.hijriYear, 1448);
      expect(period.dayNumberOf(DateTime(2026, 11, 29)), isNull);
    });

    test('during Ramadan gives the day number, ignoring the time', () {
      final period = RamadanPeriod.currentOrNext(
        DateTime(2027, 2, 20),
        dayOffset: -1,
      );
      expect(period.dayNumberOf(DateTime(2027, 2, 9, 23, 59)), 1);
      expect(period.dayNumberOf(DateTime(2027, 2, 20)), 12);
    });

    test('after Ramadan moves to next year', () {
      final period = RamadanPeriod.currentOrNext(
        DateTime(2026, 4, 1),
        dayOffset: -1,
      );
      expect(period.hijriYear, 1448);
    });

    test('ashra splits days 1-10, 11-20, 21-30', () {
      expect(RamadanPeriod.ashraOf(1), 0);
      expect(RamadanPeriod.ashraOf(10), 0);
      expect(RamadanPeriod.ashraOf(11), 1);
      expect(RamadanPeriod.ashraOf(21), 2);
      expect(RamadanPeriod.ashraOf(30), 2);
    });
  });
}
