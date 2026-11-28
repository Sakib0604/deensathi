// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appName => 'দ্বীন সাথী';

  @override
  String get tabHome => 'হোম';

  @override
  String get tabQuran => 'কুরআন';

  @override
  String get tabTracker => 'ট্র্যাকার';

  @override
  String get tabDuas => 'দোয়া';

  @override
  String get tabMore => 'আরও';

  @override
  String get sehriEnds => 'সেহরি শেষ';

  @override
  String get iftar => 'ইফতার';

  @override
  String get timeUntilIftar => 'ইফতারের বাকি';

  @override
  String get timeUntilSehri => 'সেহরির বাকি';

  @override
  String get todaysPrayers => 'আজকের নামাজ';

  @override
  String get prayerFajr => 'ফজর';

  @override
  String get prayerSunrise => 'সূর্যোদয়';

  @override
  String get prayerDhuhr => 'যোহর';

  @override
  String get prayerAsr => 'আসর';

  @override
  String get prayerMaghrib => 'মাগরিব';

  @override
  String get prayerIsha => 'এশা';

  @override
  String get next => 'পরবর্তী';

  @override
  String get comingSoon => 'শীঘ্রই আসছে';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String get errorNoInternet =>
      'ইন্টারনেট সংযোগ নেই। সংযোগ দেখে আবার চেষ্টা করুন।';

  @override
  String get errorTimeout => 'অনেক সময় লাগছে। আবার চেষ্টা করুন।';

  @override
  String get errorServerBusy =>
      'এই মুহূর্তে অনেক ভিড়। কিছুক্ষণ পরে চেষ্টা করুন।';

  @override
  String get errorGeneric => 'কিছু একটা সমস্যা হয়েছে। আবার চেষ্টা করুন।';
}
