import 'package:deensathi/core/calendar/calendar_format.dart';
import 'package:deensathi/core/calendar/hijri_date.dart';
import 'package:deensathi/core/l10n/app_localizations_bn.dart';
import 'package:deensathi/core/l10n/app_localizations_en.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:deensathi/features/prayer_times/presentation/prayer_time_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  final bn = AppLocalizationsBn();
  final en = AppLocalizationsEn();
  setUpAll(() async {
    await initializeDateFormatting('bn');
    await initializeDateFormatting('en');
  });

  test('prayer times read like the design', () {
    final iftar = DateTime(2027, 2, 9, 17, 49);
    expect(
      prayerClock(bn, prayer: Prayer.maghrib, at: iftar, bangla: true),
      'সন্ধ্যা ৫:৪৯',
    );
    expect(
      prayerClock(en, prayer: Prayer.maghrib, at: iftar, bangla: false),
      '5:49 PM',
    );
    final fajr = DateTime(2027, 2, 9, 5, 8);
    expect(
      prayerClock(bn, prayer: Prayer.fajr, at: fajr, bangla: true),
      'ভোর ৫:০৮',
    );
    expect(
      prayerClock(en, prayer: Prayer.fajr, at: fajr, bangla: false),
      '5:08 AM',
    );
  });

  test('Hijri date in both languages', () {
    const date = HijriDate(1448, 9, 1);
    expect(CalendarFormat.hijri(bn, date, bangla: true), '১ রমজান ১৪৪৮');
    expect(CalendarFormat.hijri(en, date, bangla: false), '1 Ramadan 1448');
  });

  test('civil date uses Bangla digits and month names', () {
    final text = CalendarFormat.longDate(
      DateTime(2027, 2, 9),
      'bn',
      bangla: true,
    );
    expect(text, contains('৯'));
    expect(text, contains('২০২৭'));
    expect(text, isNot(contains(RegExp('[0-9]'))));
    expect(
      CalendarFormat.longDate(DateTime(2027, 2, 9), 'en', bangla: false),
      'Tuesday, 9 February 2027',
    );
  });
}
