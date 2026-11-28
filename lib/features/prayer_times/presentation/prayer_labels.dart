import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';

/// Domain enums stay language-free; translation happens in presentation.
extension PrayerLabel on Prayer {
  String label(AppLocalizations l10n) {
    return switch (this) {
      Prayer.fajr => l10n.prayerFajr,
      Prayer.sunrise => l10n.prayerSunrise,
      Prayer.dhuhr => l10n.prayerDhuhr,
      Prayer.asr => l10n.prayerAsr,
      Prayer.maghrib => l10n.prayerMaghrib,
      Prayer.isha => l10n.prayerIsha,
    };
  }
}
