import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/utils/time_format.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';

/// "ভোর ৫:০৮" in Bangla (period named after the prayer, as people say it),
/// "5:08 AM" in English.
String prayerClock(
  AppLocalizations l10n, {
  required Prayer prayer,
  required DateTime at,
  required bool bangla,
}) {
  final period = bangla
      ? switch (prayer) {
          Prayer.fajr => l10n.periodDawn,
          Prayer.sunrise => l10n.periodMorning,
          Prayer.dhuhr => l10n.periodNoon,
          Prayer.asr => l10n.periodAfternoon,
          Prayer.maghrib => l10n.periodEvening,
          Prayer.isha => l10n.periodNight,
        }
      : (at.hour < 12 ? l10n.periodAm : l10n.periodPm);
  return l10n.timeWithPeriod(TimeFormat.clock(at, bangla: bangla), period);
}
