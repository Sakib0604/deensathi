import 'package:deensathi/core/calendar/hijri_date.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:intl/intl.dart';

/// Display helpers for dates. Kept out of widgets so they stay one-liners.
abstract final class CalendarFormat {
  /// "১৭ জমাদিউস সানি ১৪৪৮" / "17 Jumada al-Akhirah 1448".
  static String hijri(
    AppLocalizations l10n,
    HijriDate date, {
    required bool bangla,
  }) => l10n.hijriDate(
    '${date.day}'.withDigits(bangla: bangla),
    l10n.hijriMonth('${date.month}'),
    '${date.year}'.withDigits(bangla: bangla),
  );

  /// "রবিবার, ২৯ নভেম্বর ২০২৬" / "Sunday, 29 November 2026".
  static String longDate(
    DateTime date,
    String locale, {
    required bool bangla,
  }) => DateFormat(
    'EEEE, d MMMM y',
    locale,
  ).format(date).withDigits(bangla: bangla);

  /// "৯ ফেব্রুয়ারি" / "9 February".
  static String dayMonth(
    DateTime date,
    String locale, {
    required bool bangla,
  }) => DateFormat('d MMMM', locale).format(date).withDigits(bangla: bangla);

  /// "মঙ্গলবার" / "Tuesday".
  static String weekday(DateTime date, String locale) =>
      DateFormat('EEEE', locale).format(date);
}
