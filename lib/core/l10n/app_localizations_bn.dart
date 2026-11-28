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

  @override
  String get back => 'পিছনে';

  @override
  String onboardingProgress(String current, String total) {
    return 'ধাপ $current, মোট $total';
  }

  @override
  String get welcomeGreeting => 'আসসালামু আলাইকুম';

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
  String get changeLaterInSettings => 'পরে সেটিংস থেকে বদলানো যাবে';

  @override
  String get getStarted => 'শুরু করুন';

  @override
  String get chooseAreaTitle => 'আপনার এলাকা বেছে নিন';

  @override
  String get chooseAreaBody =>
      'সঠিক সেহরি, ইফতার ও নামাজের সময় দেখাতে আপনার জেলা দরকার।';

  @override
  String get useCurrentLocation => 'বর্তমান লোকেশন ব্যবহার করুন';

  @override
  String get orSearchDistrict => 'অথবা জেলা খুঁজুন';

  @override
  String locationFound(String district) {
    return 'আপনার জেলা: $district';
  }

  @override
  String get locationDenied =>
      'লোকেশনের অনুমতি পাওয়া যায়নি। নিচে থেকে জেলা বেছে নিন।';

  @override
  String get locationDisabled =>
      'ফোনের লোকেশন বন্ধ আছে। চালু করুন অথবা নিচে থেকে জেলা বেছে নিন।';

  @override
  String get locationOutsideBangladesh =>
      'আপনি বাংলাদেশের বাইরে আছেন মনে হচ্ছে। আপাতত নিচে থেকে একটি জেলা বেছে নিন।';

  @override
  String get locationFailed =>
      'লোকেশন পাওয়া যায়নি। আবার চেষ্টা করুন বা নিচে থেকে জেলা বেছে নিন।';

  @override
  String get districtSearchLabel => 'জেলার নাম';

  @override
  String get districtSearchHint => 'যেমন: ঢাকা, সিলেট';

  @override
  String get noDistrictFound => 'কোনো জেলা পাওয়া যায়নি';

  @override
  String get locationPrivacy =>
      'আপনার লোকেশন শুধু এই ফোনেই থাকে। আমরা কোথাও পাঠাই না।';

  @override
  String get remindersTitle => 'সেহরি-ইফতার মিস হবে না';

  @override
  String get remindersBody =>
      'ইন্টারনেট ছাড়াও রিমাইন্ডার আসবে। কখন আসবে, পরে সেটিংসে বদলাতে পারবেন।';

  @override
  String get reminderBeforeSehri => 'সেহরি শেষের ৩০ মিনিট আগে';

  @override
  String get reminderBeforeIftar => 'ইফতারের ১০ মিনিট আগে';

  @override
  String get reminderPrayers => 'পাঁচ ওয়াক্ত নামাজ (ঐচ্ছিক)';

  @override
  String get enableReminders => 'রিমাইন্ডার চালু করুন';

  @override
  String get notNow => 'এখন না';
}
