// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Deen Sathi';

  @override
  String get tabHome => 'Home';

  @override
  String get tabQuran => 'Quran';

  @override
  String get tabTracker => 'Tracker';

  @override
  String get tabDuas => 'Duas';

  @override
  String get tabMore => 'More';

  @override
  String get sehriEnds => 'Sehri ends';

  @override
  String get iftar => 'Iftar';

  @override
  String get timeUntilIftar => 'Time until Iftar';

  @override
  String get timeUntilSehri => 'Time until Sehri ends';

  @override
  String get todaysPrayers => 'Today\'s prayers';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get next => 'Next';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get retry => 'Try again';

  @override
  String get errorNoInternet =>
      'No internet connection. Check your connection and try again.';

  @override
  String get errorTimeout => 'This is taking too long. Try again.';

  @override
  String get errorServerBusy =>
      'It\'s very busy right now. Try again in a little while.';

  @override
  String get errorGeneric => 'Something went wrong. Try again.';
}
