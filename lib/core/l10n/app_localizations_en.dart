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

  @override
  String get back => 'Back';

  @override
  String onboardingProgress(String current, String total) {
    return 'Step $current of $total';
  }

  @override
  String get welcomeGreeting => 'Assalamu Alaikum';

  @override
  String get chooseLanguagePrompt => 'ভাষা বেছে নিন · Choose your language';

  @override
  String get languageBangla => 'বাংলা';

  @override
  String get languageBanglaHint => 'পুরো অ্যাপ বাংলায়';

  @override
  String get languageBanglaInitial => 'অ';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageEnglishHint => 'Whole app in English';

  @override
  String get languageEnglishInitial => 'A';

  @override
  String get changeLaterInSettings => 'You can change this later in Settings';

  @override
  String get getStarted => 'Get started';

  @override
  String get chooseAreaTitle => 'Choose your area';

  @override
  String get chooseAreaBody =>
      'We need your district to show accurate Sehri, Iftar and prayer times.';

  @override
  String get useCurrentLocation => 'Use current location';

  @override
  String get orSearchDistrict => 'or search for your district';

  @override
  String locationFound(String district) {
    return 'Your district: $district';
  }

  @override
  String get locationDenied =>
      'Location permission wasn\'t given. Choose your district below.';

  @override
  String get locationDisabled =>
      'Location is turned off. Turn it on, or choose your district below.';

  @override
  String get locationOutsideBangladesh =>
      'You seem to be outside Bangladesh. For now, choose a district below.';

  @override
  String get locationFailed =>
      'Couldn\'t get your location. Try again or choose your district below.';

  @override
  String get districtSearchLabel => 'District name';

  @override
  String get districtSearchHint => 'e.g. Dhaka, Sylhet';

  @override
  String get noDistrictFound => 'No district found';

  @override
  String get locationPrivacy =>
      'Your location stays on this phone. We never send it anywhere.';

  @override
  String get remindersTitle => 'Never miss Sehri or Iftar';

  @override
  String get remindersBody =>
      'Reminders work without internet. You can change when they come in Settings.';

  @override
  String get reminderBeforeSehri => '30 minutes before Sehri ends';

  @override
  String get reminderBeforeIftar => '10 minutes before Iftar';

  @override
  String get reminderPrayers => 'Five daily prayers (optional)';

  @override
  String get enableReminders => 'Turn on reminders';

  @override
  String get notNow => 'Not now';
}
