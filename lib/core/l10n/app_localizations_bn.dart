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

  @override
  String hijriMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'মুহাররম',
      '2': 'সফর',
      '3': 'রবিউল আউয়াল',
      '4': 'রবিউস সানি',
      '5': 'জমাদিউল আউয়াল',
      '6': 'জমাদিউস সানি',
      '7': 'রজব',
      '8': 'শাবান',
      '9': 'রমজান',
      '10': 'শাওয়াল',
      '11': 'জিলকদ',
      '12': 'জিলহজ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String hijriDate(String day, String month, String year) {
    return '$day $month $year';
  }

  @override
  String ramadanDay(String day) {
    return '$day রমজান';
  }

  @override
  String nextPrayerIs(String prayer) {
    return 'পরবর্তী নামাজ: $prayer';
  }

  @override
  String changeLocation(String district) {
    return 'লোকেশন: $district';
  }

  @override
  String get fullTimetable => 'পুরো সময়সূচি';

  @override
  String ramadanTimetableTitle(String year) {
    return 'রমজান সময়সূচি $year';
  }

  @override
  String districtName(String district) {
    return '$district জেলা';
  }

  @override
  String get ashraMercy => 'রহমত';

  @override
  String get ashraForgiveness => 'মাগফিরাত';

  @override
  String get ashraSalvation => 'নাজাত';

  @override
  String ashraRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get columnFast => 'রোজা';

  @override
  String get columnDate => 'তারিখ';

  @override
  String get columnSehri => 'সেহরি';

  @override
  String get moonSightingNote =>
      'চাঁদ দেখার উপর নির্ভর করে রমজান এক দিন আগে-পরে শুরু হতে পারে। ঘোষণা এলে সময়সূচি নিজে থেকেই ঠিক হয়ে যাবে।';

  @override
  String timeWithPeriod(String time, String period) {
    return '$period $time';
  }

  @override
  String get periodAm => 'পূর্বাহ্ণ';

  @override
  String get periodPm => 'অপরাহ্ণ';

  @override
  String get periodDawn => 'ভোর';

  @override
  String get periodMorning => 'সকাল';

  @override
  String get periodNoon => 'দুপুর';

  @override
  String get periodAfternoon => 'বিকাল';

  @override
  String get periodEvening => 'সন্ধ্যা';

  @override
  String get periodNight => 'রাত';

  @override
  String get today => 'আজ';

  @override
  String get khatmTitle => 'খতম পরিকল্পনা';

  @override
  String get khatmGoalOnce => 'লক্ষ্য: রমজানে ১ বার খতম';

  @override
  String khatmTodayGoal(String day) {
    return 'আজকের লক্ষ্য · রোজা $day';
  }

  @override
  String khatmOfTarget(String target) {
    return '/ $target পৃষ্ঠা';
  }

  @override
  String khatmRingLabel(String read, String target) {
    return 'আজ $read / $target পৃষ্ঠা পড়া হয়েছে';
  }

  @override
  String get khatmHowManyToday => 'আজ কত পৃষ্ঠা পড়লেন?';

  @override
  String get khatmRemovePage => 'এক পৃষ্ঠা কমান';

  @override
  String get khatmAddPage => 'এক পৃষ্ঠা বাড়ান';

  @override
  String khatmContinueFrom(String juz, String page) {
    return 'পারা $juz, পৃষ্ঠা $page থেকে পড়ুন';
  }

  @override
  String get khatmWhole => 'পুরো খতম';

  @override
  String khatmPagesProgress(String read, String total) {
    return '$read / $total পৃষ্ঠা';
  }

  @override
  String khatmDaysLeft(String days) {
    return '$days দিন বাকি · পিছিয়ে পড়লে বাকি দিনগুলোর লক্ষ্য নিজে থেকে ঠিক হয়ে যাবে';
  }

  @override
  String get khatmGroupLink => 'পরিবার বা বন্ধুদের সাথে গ্রুপ খতম';

  @override
  String get khatmThirtyDays => '৩০ দিনের হিসাব';

  @override
  String get khatmLegendDone => 'পূর্ণ';

  @override
  String get khatmLegendShort => 'কম পড়া';

  @override
  String get khatmLegendUpcoming => 'বাকি';

  @override
  String khatmFastNumber(String day) {
    return 'রোজা $day';
  }

  @override
  String get khatmComplete => 'আলহামদুলিল্লাহ! খতম সম্পূর্ণ হয়েছে।';

  @override
  String khatmBeforeRamadan(String target) {
    return 'রমজান শুরু হলে এখানে প্রতিদিনের লক্ষ্য দেখাবে। প্রতিদিন $target পৃষ্ঠা পড়লে ৩০ দিনে খতম হবে।';
  }

  @override
  String khatmHomeToday(String target, String juz) {
    return 'আজকের লক্ষ্য: $target পৃষ্ঠা · পারা $juz';
  }

  @override
  String khatmHomeBefore(String target) {
    return 'রমজানে প্রতিদিন $target পৃষ্ঠা';
  }

  @override
  String get featureOff => 'এই ফিচার এখন বন্ধ আছে';

  @override
  String get quranSearchHint => 'সূরার নাম বা নম্বর';

  @override
  String get quranLastRead => 'শেষ যেখানে পড়েছেন';

  @override
  String get quranContinue => 'চালিয়ে যান';

  @override
  String quranSurahAyah(String surah, String ayah) {
    return '$surah · আয়াত $ayah';
  }

  @override
  String get quranTabSurah => 'সূরা';

  @override
  String get quranTabPara => 'পারা';

  @override
  String get quranTabBookmarks => 'বুকমার্ক';

  @override
  String get quranMeccan => 'মক্কী';

  @override
  String get quranMedinan => 'মাদানী';

  @override
  String quranSurahMeta(String type, String count) {
    return '$type · $count আয়াত';
  }

  @override
  String quranParaName(String number) {
    return 'পারা $number';
  }

  @override
  String quranParaStart(String surah, String ayah, String page) {
    return 'শুরু: $surah $ayah · পৃষ্ঠা $page';
  }

  @override
  String get quranNoBookmarks =>
      'কোনো বুকমার্ক নেই। আয়াতের বুকমার্ক চিহ্নে চাপ দিয়ে সংরক্ষণ করুন।';

  @override
  String get quranNoSurahFound => 'কোনো সূরা পাওয়া যায়নি';

  @override
  String quranReaderSubtitle(String number, String type, String count) {
    return 'সূরা $number · $type · $count আয়াত';
  }

  @override
  String get quranTranslation => 'অনুবাদ';

  @override
  String get quranTextSettings => 'লেখার আকার ও অনুবাদ';

  @override
  String get quranTextSize => 'লেখার আকার';

  @override
  String get quranSmaller => 'ছোট করুন';

  @override
  String get quranLarger => 'বড় করুন';

  @override
  String get quranChooseTranslation => 'অনুবাদ বেছে নিন';

  @override
  String quranTranslationVersion(String publisher, String version) {
    return '$publisher · সংস্করণ $version';
  }

  @override
  String get quranLastReadMarker => 'শেষ পড়া';

  @override
  String get quranBookmarkAdd => 'আয়াতটি বুকমার্ক করুন';

  @override
  String get quranBookmarkRemove => 'বুকমার্ক সরান';

  @override
  String get quranFootnotes => 'টীকা';

  @override
  String quranAyahNumber(String number) {
    return 'আয়াত $number';
  }

  @override
  String get quranSajda => 'সিজদা';

  @override
  String get moreQibla => 'কিবলা';

  @override
  String get moreTasbih => 'তাসবিহ';

  @override
  String get moreTimetable => 'রমজান সময়সূচি';

  @override
  String get moreZakat => 'যাকাত হিসাব';

  @override
  String get moreSettings => 'সেটিংস';

  @override
  String get moreGroupKhatm => 'গ্রুপ খতম';

  @override
  String get moreAccount => 'অ্যাকাউন্ট ও সিঙ্ক';

  @override
  String get moreSources => 'তথ্যসূত্র ও গোপনীয়তা';

  @override
  String get moreSoon => 'শীঘ্রই';

  @override
  String get moreFooter => 'বিজ্ঞাপনমুক্ত · আপনার তথ্য এই ফোনেই থাকে';

  @override
  String get settingsPrayerSection => 'নামাজের সময়';

  @override
  String get settingsLocation => 'লোকেশন';

  @override
  String get settingsMethod => 'হিসাবের পদ্ধতি';

  @override
  String get settingsMadhab => 'আসরের মাযহাব';

  @override
  String get settingsAdjust => 'সময় সমন্বয় (মিনিট)';

  @override
  String get settingsAdjustAuto => 'স্বয়ংক্রিয়';

  @override
  String get settingsAdjustCustom => 'নিজে বদলানো';

  @override
  String get settingsAppSection => 'অ্যাপ';

  @override
  String get settingsLanguage => 'ভাষা';

  @override
  String get methodKarachi => 'করাচি (ইউনিভার্সিটি অব ইসলামিক সায়েন্সেস)';

  @override
  String get methodKarachiHint => 'বাংলাদেশ, ভারত, পাকিস্তান · প্রস্তাবিত';

  @override
  String get methodMwl => 'মুসলিম ওয়ার্ল্ড লীগ';

  @override
  String get methodMwlHint => 'ইউরোপ ও অন্যান্য অঞ্চল';

  @override
  String get methodUmmAlQura => 'উম্মুল কুরা';

  @override
  String get methodUmmAlQuraHint => 'সৌদি আরব';

  @override
  String get methodIsna => 'ISNA';

  @override
  String get methodIsnaHint => 'উত্তর আমেরিকা';

  @override
  String get madhabHanafi => 'হানাফি';

  @override
  String get madhabShafi => 'শাফেয়ি ও অন্যান্য';

  @override
  String get prayerSettingsTitle => 'নামাজের সময়ের হিসাব';

  @override
  String prayerCalibrated(String district) {
    return '$district জেলার জন্য ইসলামিক ফাউন্ডেশনের সময়সূচির সাথে মিলিয়ে নেওয়া হয়েছে';
  }

  @override
  String get prayerAdjustTitle => 'নিজে সময় সমন্বয় (মিনিট)';

  @override
  String get prayerAdjustHint =>
      'শুধু আপনার এলাকার মসজিদের সময়ের সাথে না মিললে বদলান।';

  @override
  String prayerAdjustLess(String prayer) {
    return '$prayer এক মিনিট কমান';
  }

  @override
  String prayerAdjustMore(String prayer) {
    return '$prayer এক মিনিট বাড়ান';
  }

  @override
  String locationSaved(String district) {
    return 'এখন থেকে $district জেলার সময় দেখাবে।';
  }

  @override
  String get save => 'সংরক্ষণ করুন';

  @override
  String get sourcesTitle => 'তথ্যসূত্র ও অ্যাপ সম্পর্কে';

  @override
  String get sourcesQuranArabic => 'কুরআনের আরবি পাঠ';

  @override
  String get sourcesTanzil => 'Tanzil Project · CC BY 3.0 · অপরিবর্তিত';

  @override
  String get sourcesBanglaTranslations => 'বাংলা অনুবাদ';

  @override
  String get sourcesEnglishTranslation => 'English translation';

  @override
  String sourcesTranslationLine(String publisher, String version) {
    return '$publisher · QuranEnc.com · সংস্করণ $version';
  }

  @override
  String get sourcesReportErrors => 'অনুবাদে ভুল পেলে QuranEnc-কে জানান';

  @override
  String get sourcesPrayerTimes => 'নামাজের সময়';

  @override
  String get sourcesPrayerTimesBody =>
      'জ্যোতির্বিজ্ঞানভিত্তিক হিসাব (adhan_dart, MIT), বাংলাদেশে ইসলামিক ফাউন্ডেশনের জেলাভিত্তিক সময়সূচির সাথে মিলিয়ে নেওয়া।';

  @override
  String get sourcesDistricts => 'জেলার অবস্থান';

  @override
  String get sourcesDistrictsBody => 'bangladesh-geocode, Nuhil Mehdy (MIT)।';

  @override
  String get sourcesPrivacy => 'গোপনীয়তা নীতি';

  @override
  String get sourcesLicenses => 'ওপেন সোর্স লাইসেন্স';

  @override
  String get sourcesFooter => 'দ্বীন সাথী · বিজ্ঞাপনমুক্ত';

  @override
  String get methodKarachiShort => 'করাচি';

  @override
  String get sourcesTanzilTitle => 'Tanzil Quran Text (Uthmani)';

  @override
  String get linkOpenFailed => 'লিংকটি খোলা যায়নি। কপি করে নিন।';

  @override
  String get trackerPrivateNote => 'তথ্য শুধু এই ফোনে থাকে';

  @override
  String trackerBeforeRamadan(String date) {
    return 'রমজান শুরু হবে $date। সেদিন থেকে এখানে রোজা, নামাজ, তারাবিহ আর কুরআন পাঠের হিসাব রাখতে পারবেন।';
  }

  @override
  String trackerTodayProgress(String day) {
    return 'রোজা $day · আজকের অগ্রগতি';
  }

  @override
  String trackerDayProgress(String day) {
    return 'রোজা $day · অগ্রগতি';
  }

  @override
  String trackerDoneCount(String done, String total) {
    return '$done / $total সম্পন্ন';
  }

  @override
  String get trackerStreak => 'দিন টানা';

  @override
  String trackerStreakLabel(String days) {
    return 'টানা $days দিন রোজা';
  }

  @override
  String trackerDayCell(String weekday, String day) {
    return '$weekday, রোজা $day';
  }

  @override
  String get trackerFast => 'রোজা';

  @override
  String get trackerTaraweeh => 'তারাবিহ';

  @override
  String get trackerQuran => 'কুরআন পাঠ';

  @override
  String get duasCategoryRamadan => 'রমজান';

  @override
  String get duasCategoryMorningEvening => 'সকাল-সন্ধ্যা';

  @override
  String get duasCategoryPrayer => 'নামাজ';

  @override
  String get duasCategoryDaily => 'দৈনন্দিন';

  @override
  String get duasPronunciation => 'উচ্চারণ';

  @override
  String get duasMeaning => 'অর্থ';

  @override
  String duasSource(String source) {
    return 'সূত্র: $source';
  }

  @override
  String get duasCopy => 'কপি করুন';

  @override
  String get duasCopied => 'দোয়াটি কপি হয়েছে';

  @override
  String get tasbihReset => 'শূন্য থেকে শুরু';

  @override
  String get tasbihSubhanallah => 'সুবহানাল্লাহ';

  @override
  String get tasbihAlhamdulillah => 'আলহামদুলিল্লাহ';

  @override
  String get tasbihAllahuAkbar => 'আল্লাহু আকবার';

  @override
  String get tasbihSubhanallahMeaning => 'আল্লাহ পবিত্র';

  @override
  String get tasbihAlhamdulillahMeaning => 'সমস্ত প্রশংসা আল্লাহর';

  @override
  String get tasbihAllahuAkbarMeaning => 'আল্লাহ সবচেয়ে মহান';

  @override
  String tasbihOfTarget(String target) {
    return '/ $target';
  }

  @override
  String get tasbihDone => 'সম্পন্ন';

  @override
  String tasbihTapLabel(String dhikr, String count) {
    return '$dhikr গণনা, এখন $count';
  }

  @override
  String get tasbihHint => 'যেকোনো জায়গায় চাপ দিন · প্রতি চাপে হালকা কম্পন';

  @override
  String get tasbihTodayTotal => 'আজ মোট';

  @override
  String tasbihTimes(String count) {
    return '$count বার';
  }

  @override
  String qiblaFrom(String district) {
    return '$district থেকে কিবলার দিক';
  }

  @override
  String get qiblaFacing => 'আপনি কিবলার দিকে আছেন';

  @override
  String get qiblaTurnLeft => 'বাঁ দিকে ঘুরুন';

  @override
  String get qiblaTurnRight => 'ডান দিকে ঘুরুন';

  @override
  String get qiblaAngle => 'কিবলার কোণ';

  @override
  String get qiblaDirection => 'দিক';

  @override
  String qiblaDegrees(String degrees) {
    return '$degrees°';
  }

  @override
  String qiblaDistance(String km) {
    return 'মক্কা এখান থেকে প্রায় $km কিমি';
  }

  @override
  String qiblaCompassLabel(String degrees) {
    return 'কম্পাস: কিবলা উত্তর থেকে $degrees ডিগ্রি';
  }

  @override
  String get qiblaCalibrateTip =>
      'ফোন সমতল রাখুন। দিক ঠিক না দেখালে ফোনটি বাতাসে ৮-এর মতো কয়েকবার ঘোরান। চুম্বক বা ধাতব জিনিস থেকে দূরে থাকুন।';

  @override
  String qiblaNoCompass(String degrees) {
    return 'এখানে কম্পাস নেই, তাই ছবিতে উত্তর ওপরে রাখা আছে। ফোনের কম্পাস বা সূর্য দেখে উত্তর ঠিক করুন, তারপর উত্তর থেকে ঘড়ির কাঁটার দিকে $degrees° ঘুরলেই কিবলা।';
  }

  @override
  String get compassN => 'উ';

  @override
  String get compassE => 'পূ';

  @override
  String get compassS => 'দ';

  @override
  String get compassW => 'প';

  @override
  String get directionNorth => 'উত্তর';

  @override
  String get directionNorthEast => 'উত্তর-পূর্ব';

  @override
  String get directionEast => 'পূর্ব';

  @override
  String get directionSouthEast => 'দক্ষিণ-পূর্ব';

  @override
  String get directionSouth => 'দক্ষিণ';

  @override
  String get directionSouthWest => 'দক্ষিণ-পশ্চিম';

  @override
  String get directionWest => 'পশ্চিম';

  @override
  String get directionNorthWest => 'উত্তর-পশ্চিম';

  @override
  String get reminderChannelFasting => 'সেহরি ও ইফতার';

  @override
  String get reminderChannelPrayer => 'নামাজের সময়';

  @override
  String reminderSehriTitle(String minutes) {
    return 'সেহরির আর $minutes মিনিট বাকি';
  }

  @override
  String reminderSehriBody(String time, String place) {
    return 'সেহরি শেষ $time · $place';
  }

  @override
  String reminderIftarTitle(String minutes) {
    return 'ইফতারের আর $minutes মিনিট বাকি';
  }

  @override
  String reminderIftarBody(String time, String place) {
    return 'ইফতার $time · $place';
  }

  @override
  String reminderPrayerTitle(String prayer) {
    return 'নামাজের সময়: $prayer';
  }

  @override
  String reminderPrayerBody(String time, String place) {
    return '$time · $place';
  }

  @override
  String get settingsRemindersSection => 'রিমাইন্ডার';

  @override
  String get settingsReminderSehri => 'সেহরির রিমাইন্ডার';

  @override
  String settingsReminderSehriSub(String minutes) {
    return 'শেষ সময়ের $minutes মিনিট আগে';
  }

  @override
  String get settingsReminderIftar => 'ইফতারের রিমাইন্ডার';

  @override
  String settingsReminderIftarSub(String minutes) {
    return 'ইফতারের $minutes মিনিট আগে';
  }

  @override
  String get settingsReminderPrayers => 'নামাজের সময়';

  @override
  String get settingsReminderPrayersSub => 'প্রতি ওয়াক্ত শুরু হলে নোটিফিকেশন';

  @override
  String get settingsReminderDenied =>
      'নোটিফিকেশনের অনুমতি দেওয়া হয়নি। ফোনের সেটিংস থেকে চালু করুন।';

  @override
  String get settingsExactAlarmNotice =>
      'সময়মতো রিমাইন্ডারের জন্য \"অ্যালার্ম ও রিমাইন্ডার\" অনুমতি দিন, না হলে কয়েক মিনিট দেরি হতে পারে।';

  @override
  String get settingsExactAlarmAllow => 'অনুমতি দিন';

  @override
  String get settingsBatteryNotice =>
      'কিছু ফোনে ব্যাটারি সেভার রিমাইন্ডার বন্ধ করে দেয়।';

  @override
  String get settingsBatteryHelpLink => 'ঠিক করার নিয়ম দেখুন';

  @override
  String get batteryHelpTitle => 'রিমাইন্ডার ঠিকমতো পেতে';

  @override
  String get batteryHelpIntro =>
      'অনেক ফোন ব্যাটারি বাঁচাতে বন্ধ থাকা অ্যাপের নোটিফিকেশন আটকে দেয়। নিচের ধাপগুলো একবার করে নিন।';

  @override
  String get batteryHelpStepBattery =>
      'সেটিংস › অ্যাপস › দ্বীন সাথী › ব্যাটারি: \"সীমাবদ্ধ নয়\" (Unrestricted) বেছে নিন।';

  @override
  String get batteryHelpStepXiaomi =>
      'শাওমি/রেডমি/পোকো: অ্যাপের তথ্যে \"অটোস্টার্ট\" চালু করুন এবং ব্যাটারি সেভারে \"নো রেস্ট্রিকশন\" দিন।';

  @override
  String get batteryHelpStepSamsung =>
      'স্যামসাং: সেটিংস › ব্যাটারি › ব্যাকগ্রাউন্ড ব্যবহারের সীমা থেকে দ্বীন সাথীকে \"কখনো ঘুমাবে না\" তালিকায় রাখুন।';

  @override
  String get batteryHelpStepOther =>
      'অপো/ভিভো/রিয়েলমি: অ্যাপের তথ্যে \"অটো লঞ্চ\" ও \"ব্যাকগ্রাউন্ডে চলতে দিন\" চালু করুন।';

  @override
  String get batteryHelpStepExact =>
      'দ্বীন সাথীর \"অ্যালার্ম ও রিমাইন্ডার\" অনুমতি চালু রাখুন।';

  @override
  String get batteryHelpOpenApp =>
      'অ্যাপ খুললেই রিমাইন্ডার নতুন করে সাজানো হয়, তাই মাঝে মাঝে অ্যাপটি খুলুন।';

  @override
  String get lastNightsTitle => 'শেষ দশ রাত';

  @override
  String lastNightsTonight(String night) {
    return 'আজ রমজানের $nightতম রাত';
  }

  @override
  String get lastNightsOdd => 'বিজোড় রাত';

  @override
  String get lastNightsHint =>
      'রমজানের শেষ দশকের বিজোড় রাতগুলোতে লাইলাতুল কদর তালাশ করুন। (সহিহ বুখারি ২০১৭)';

  @override
  String lastNightsNight(String night) {
    return '$nightতম রাত';
  }

  @override
  String get lastNightsDua => 'লাইলাতুল কদরের দোয়া';

  @override
  String widgetNext(String prayer) {
    return 'পরবর্তী: $prayer';
  }

  @override
  String widgetEvent(String name, String time) {
    return '$name $time';
  }

  @override
  String widgetPlaceDate(String place, String day, String month) {
    return '$place · $day $month';
  }

  @override
  String get widgetOpenApp => 'সময় হালনাগাদ করতে অ্যাপ খুলুন';

  @override
  String get announcementChannel => 'ঘোষণা';

  @override
  String get settingsPrivacySection => 'গোপনীয়তা';

  @override
  String get settingsCrashReports => 'ক্র্যাশ রিপোর্ট পাঠান';

  @override
  String get settingsCrashReportsSub =>
      'অ্যাপ বন্ধ হয়ে গেলে কারণ খুঁজে ঠিক করতে সাহায্য করে। আপনার এলাকা, ট্র্যাকার বা কুরআন পড়ার তথ্য এতে থাকে না।';

  @override
  String get cancel => 'বাতিল';

  @override
  String get errorNotAllowed =>
      'এখন এটা করা যাচ্ছে না। গ্রুপটি দেখে আবার চেষ্টা করুন।';

  @override
  String get groupSubtitle => 'একসাথে ৩০ পারা';

  @override
  String groupMembers(int count, String number) {
    return '$number জন সদস্য';
  }

  @override
  String groupDaysLeft(int count, String number) {
    return 'আর $number দিন';
  }

  @override
  String get groupLastDay => 'আজ শেষ দিন';

  @override
  String get groupOverdue => 'সময় শেষ';

  @override
  String get groupCompletedPill => 'সম্পূর্ণ';

  @override
  String get groupArchivedPill => 'আর্কাইভ';

  @override
  String get groupPrivacy =>
      'গ্রুপ শুধু আমন্ত্রণে খোলে। কোড ছাড়া কেউ খুঁজে পাবে না।';

  @override
  String get groupEmptyTitle => 'একসাথে কুরআন খতম করুন';

  @override
  String get groupEmptyBody =>
      'পরিবার বা বন্ধুদের সাথে ৩০ পারা ভাগ করে নিন। যার যার অংশ পড়বেন, অগ্রগতি সবাই মিলে দেখবেন।';

  @override
  String get groupNew => 'নতুন গ্রুপ বানান';

  @override
  String get groupJoinWithCode => 'কোড দিয়ে যোগ দিন';

  @override
  String get groupYourName => 'গ্রুপে আপনার নাম';

  @override
  String get groupBlocked =>
      'আপনি এখন গ্রুপ বানাতে বা যোগ দিতে পারবেন না। যেসব গ্রুপে আছেন, সেগুলো ছাড়তে পারবেন।';

  @override
  String get groupGone => 'এই গ্রুপটি আপনার জন্য আর খোলা নেই।';

  @override
  String get groupForget => 'তালিকা থেকে সরান';

  @override
  String get groupNameSheetTitle => 'গ্রুপে আপনাকে কী নামে দেখাবে?';

  @override
  String get groupDisplayName => 'দেখানো নাম';

  @override
  String get groupDisplayNameHint => 'যেমন: রাফি';

  @override
  String get groupDisplayNameHelper => 'শুধু আপনার গ্রুপের সদস্যরা দেখবে।';

  @override
  String get groupPhoneOnly =>
      'ইমেইল বা ফোন নম্বর লাগবে না। গ্রুপগুলো এই ফোনের সাথে যুক্ত: অ্যাপ মুছে ফেললে আর ঢুকতে পারবেন না।';

  @override
  String groupNameInvalid(String max) {
    return 'সর্বোচ্চ $max অক্ষরের একটি নাম লিখুন।';
  }

  @override
  String get groupContinue => 'এগিয়ে যান';

  @override
  String get groupName => 'গ্রুপের নাম';

  @override
  String get groupNameHint => 'যেমন: আমাদের পরিবার';

  @override
  String get groupSplitTitle => 'পারা ভাগ';

  @override
  String get groupSplitChoose => 'সদস্যরা বেছে নেবে';

  @override
  String get groupSplitChooseSub => 'যার যে পারা ইচ্ছা, সে নেবে';

  @override
  String get groupSplitEven => 'সমান ভাগ';

  @override
  String get groupSplitEvenSub => 'সবাই যোগ দিলে আপনি ভাগ করে দেবেন';

  @override
  String get groupDeadlineTitle => 'শেষ করার সময়';

  @override
  String get groupDeadlineTen => '১০ দিন';

  @override
  String get groupDeadlineTwenty => '২০ দিন';

  @override
  String get groupDeadlineRamadan => 'রমজানের মধ্যে';

  @override
  String get groupDeadlineKeep => 'এখনকার তারিখই থাকুক';

  @override
  String groupUntil(String date) {
    return '$date পর্যন্ত';
  }

  @override
  String get groupMaxMembers => 'সর্বোচ্চ সদস্য';

  @override
  String get groupCreate => 'গ্রুপ বানান';

  @override
  String get groupSettings => 'গ্রুপের সেটিংস';

  @override
  String get groupJoinTitle => 'গ্রুপে যোগ দিন';

  @override
  String get groupJoinBody =>
      'গ্রুপের কারও কাছ থেকে আমন্ত্রণ লিংক বা কোড নিয়ে এখানে পেস্ট করুন।';

  @override
  String get groupInviteCode => 'আমন্ত্রণ কোড';

  @override
  String get groupPaste => 'পেস্ট করুন';

  @override
  String get groupJoin => 'যোগ দিন';

  @override
  String get groupCodeWrong =>
      'এই কোডটি কাজ করছে না। হয়তো বদলে গেছে, নতুন কোডটি চেয়ে নিন।';

  @override
  String get groupFullOrClosed =>
      'যোগ দেওয়া যাচ্ছে না: গ্রুপটি ভরে গেছে বা বন্ধ।';

  @override
  String groupLimitReached(String groups, String owned) {
    return 'আপনি সীমায় পৌঁছে গেছেন: মোট $groupsটি গ্রুপ, নিজের $ownedটি।';
  }

  @override
  String get groupConflict =>
      'এর মধ্যে গ্রুপে পরিবর্তন হয়েছে। এখন সর্বশেষ অবস্থা দেখছেন।';

  @override
  String get groupProgress => 'গ্রুপের অগ্রগতি';

  @override
  String groupJuzDone(String done, String total) {
    return '$done / $total পারা সম্পন্ন';
  }

  @override
  String groupRound(String number) {
    return 'খতম $number';
  }

  @override
  String get groupLegendDone => 'সম্পন্ন';

  @override
  String get groupLegendMine => 'আমার';

  @override
  String get groupLegendTaken => 'নেওয়া';

  @override
  String get groupLegendFree => 'খালি';

  @override
  String get groupMe => 'আমি';

  @override
  String groupJuz(String number) {
    return 'পারা $number';
  }

  @override
  String groupJuzLabel(String number, String state) {
    return 'পারা $number, $state';
  }

  @override
  String groupJuzTakenBy(String name) {
    return '$name পড়ছেন';
  }

  @override
  String groupJuzDoneBy(String name) {
    return '$name পড়েছেন';
  }

  @override
  String get groupJuzMine => 'এটি আপনার পড়ার পারা';

  @override
  String get groupJuzMineDone => 'আপনি পড়েছেন';

  @override
  String get groupJuzFree => 'এখনো কেউ নেয়নি';

  @override
  String get groupTake => 'আমি পড়ব';

  @override
  String get groupMarkDone => 'পড়া শেষ';

  @override
  String get groupUndoDone => 'এখনো পড়া হয়নি';

  @override
  String get groupRelease => 'পারাটি ছেড়ে দিন';

  @override
  String get groupReleaseOther => 'ফিরিয়ে নিন';

  @override
  String get groupAssign => 'কোনো সদস্যকে দিন';

  @override
  String groupAssignTitle(String number) {
    return 'পারা $number কে পড়বেন?';
  }

  @override
  String groupYourJuz(String list) {
    return 'আপনার পারা: $list';
  }

  @override
  String get groupYourJuzSub => 'একটি পড়া শেষ হলে জানান';

  @override
  String groupFinishJuz(String number) {
    return 'পারা $number শেষ';
  }

  @override
  String get groupPickHint => 'খালি পারায় চাপ দিয়ে বেছে নিন';

  @override
  String get groupMembersTitle => 'সদস্য';

  @override
  String groupMemberStats(String done, String total) {
    return '$total পারার মধ্যে $done পারা পড়েছেন';
  }

  @override
  String get groupMemberNoJuz => 'এখনো কোনো পারা নেই';

  @override
  String get groupOwner => 'পরিচালক';

  @override
  String get groupInvite => 'আমন্ত্রণ';

  @override
  String get groupInviteBody =>
      'যাদের গ্রুপে চান, তাদের লিংকটি পাঠান। কোড লিখেও যোগ দেওয়া যায়। লিংক বা কোড থাকলে যে কেউ যোগ দিতে পারবে।';

  @override
  String get groupCopyCode => 'কোড কপি করুন';

  @override
  String get groupCodeCopied => 'কোড কপি হয়েছে';

  @override
  String get groupNewCode => 'নতুন কোড বানান';

  @override
  String get groupNewCodeBody =>
      'পুরনো কোড আর কাজ করবে না। সদস্যরা গ্রুপেই থাকবেন।';

  @override
  String get groupNewCodeDone => 'নতুন কোড তৈরি';

  @override
  String get groupMore => 'আরও অপশন';

  @override
  String get groupSplitNow => 'এখন সমান ভাগ করুন';

  @override
  String groupSplitNowBody(String number) {
    return 'যেসব পারা এখনো পড়া হয়নি, সেগুলো $number জন সদস্যের মধ্যে নতুন করে ভাগ হবে।';
  }

  @override
  String get groupSplitCard => 'সবাই যোগ দিয়েছেন? পারা ভাগ করে দিন।';

  @override
  String get groupLeave => 'গ্রুপ ছাড়ুন';

  @override
  String get groupLeaveBody =>
      'আপনার না-পড়া পারাগুলো খালি হয়ে যাবে। যা পড়েছেন, তা থাকবে।';

  @override
  String groupLeaveOwnerBody(String name) {
    return 'আপনার না-পড়া পারাগুলো খালি হবে, আর $name পরিচালক হবেন।';
  }

  @override
  String get groupLeaveLastBody => 'আপনি একমাত্র সদস্য, তাই গ্রুপটি মুছে যাবে।';

  @override
  String get groupDelete => 'গ্রুপ মুছুন';

  @override
  String get groupDeleteBody =>
      'গ্রুপ ও তার অগ্রগতি সবার জন্য মুছে যাবে। এটি আর ফেরানো যাবে না।';

  @override
  String get groupHandOver => 'পরিচালক বানান';

  @override
  String groupHandOverBody(String name) {
    return '$name পরিচালক হবেন, আপনি সদস্য হিসেবে থাকবেন।';
  }

  @override
  String get groupRemove => 'গ্রুপ থেকে বাদ দিন';

  @override
  String groupRemoveBody(String name) {
    return '$name-এর না-পড়া পারাগুলো খালি হবে। আমন্ত্রণ কোডও বদলে যাবে, আগে পাঠানো কোড আর কাজ করবে না।';
  }

  @override
  String get groupCompleteTitle => 'আলহামদুলিল্লাহ, খতম সম্পন্ন হয়েছে';

  @override
  String get groupCompleteBody => '৩০ পারাই পড়া হয়েছে।';

  @override
  String get groupNextRound => 'আরেকটি খতম শুরু করুন';

  @override
  String get groupArchivedNotice =>
      'গ্রুপটি আর্কাইভ করা হয়েছে। দেখা যাবে, বদলানো যাবে না।';

  @override
  String get moreFooterOnline => 'বিজ্ঞাপনমুক্ত · শুধু গ্রুপ খতম অনলাইনে যায়';

  @override
  String get copyFailed => 'কপি করা গেল না। লেখাটি চেপে ধরে কপি করুন।';

  @override
  String get pasteFailed => 'পেস্ট করা গেল না। ঘরটি চেপে ধরে পেস্ট করুন।';

  @override
  String get groupReport => 'রিপোর্ট করুন';

  @override
  String get groupReportGroup => 'গ্রুপ রিপোর্ট করুন';

  @override
  String groupReportTitle(String name) {
    return '$name সম্পর্কে রিপোর্ট';
  }

  @override
  String get groupReportBody =>
      'কী সমস্যা? দ্বীন সাথী টিম আপনার রিপোর্ট দেখবে। কে রিপোর্ট করেছে, তা গ্রুপকে জানানো হয় না।';

  @override
  String get groupReportName => 'আপত্তিকর নাম';

  @override
  String get groupReportBehaviour => 'খারাপ আচরণ';

  @override
  String get groupReportSpam => 'স্প্যাম বা বিজ্ঞাপন';

  @override
  String get groupReportOther => 'অন্য কিছু';

  @override
  String get groupReportSend => 'রিপোর্ট পাঠান';

  @override
  String get groupReportDone => 'রিপোর্ট পাঠানো হয়েছে। ধন্যবাদ।';

  @override
  String get groupReportRefused =>
      'রিপোর্ট পাঠানো যায়নি। হয়তো আগেই রিপোর্ট করেছেন; একবারই যথেষ্ট।';

  @override
  String get groupHiddenMember => 'লুকানো সদস্য';

  @override
  String get groupHide => 'নাম লুকান';

  @override
  String get groupHideDone => 'নাম লুকানো হয়েছে, শুধু আপনার ফোনে।';

  @override
  String get groupShow => 'নাম দেখান';

  @override
  String get groupCopyLink => 'আমন্ত্রণ লিংক কপি করুন';

  @override
  String get groupLinkCopied => 'লিংক কপি হয়েছে';

  @override
  String get accountTitle => 'অ্যাকাউন্ট';

  @override
  String get accountNone =>
      'আপনার কোনো অনলাইন অ্যাকাউন্ট নেই। নামাজের সময়, কুরআন ও ট্র্যাকার ব্যবহার করতে অ্যাকাউন্ট লাগে না। শুধু গ্রুপ খতমের মতো অনলাইন সুবিধা ব্যবহার করলে তৈরি হয়।';

  @override
  String accountGroups(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$shownটি গ্রুপে আছেন',
      zero: 'কোনো গ্রুপে নেই',
    );
    return '$_temp0';
  }

  @override
  String get accountAbout =>
      'এই অ্যাকাউন্ট শুধু গ্রুপ খতমের জন্য, আর শুধু এই ফোনের। এতে আপনার দেওয়া নাম ও আপনি কোন কোন গ্রুপে আছেন, তা থাকে।';

  @override
  String get accountDelete => 'অ্যাকাউন্ট মুছুন';

  @override
  String get accountDeleteTitle => 'অ্যাকাউন্ট মুছে ফেলবেন?';

  @override
  String get accountDeleteBody =>
      'আপনি সব গ্রুপ থেকে বের হয়ে যাবেন এবং আপনার নাম মুছে যাবে। আপনার পরিচালিত গ্রুপ সবচেয়ে পুরোনো সদস্যের কাছে যাবে; গ্রুপে শুধু আপনি থাকলে সেটি মুছে যাবে। আপনার শেষ করা পারা নাম ছাড়া গ্রুপে গোনা থাকবে। ট্র্যাকার সিঙ্ক চালু থাকলে অনলাইন কপিও মুছে যাবে। এটি আর ফেরানো যাবে না।\n\nএই ফোনের ট্র্যাকার, বুকমার্ক ও সেটিংস থাকবে।';

  @override
  String get accountDeleted => 'অ্যাকাউন্ট মুছে গেছে';

  @override
  String get accountDeleteFailed =>
      'সবকিছু মোছা যায়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।';

  @override
  String get accountDeleteBlocked =>
      'আপনি সব গ্রুপ থেকে বের হয়েছেন। অ্যাকাউন্টটি ব্লক করা, তাই বাকিটা মুছতে আমাদের লিখুন; ঠিকানা গোপনীয়তা নীতিতে আছে।';

  @override
  String get accountAboutGoogle =>
      'এই অ্যাকাউন্টে থাকে আপনার Google ইমেইল, গ্রুপ খতমের নাম ও গ্রুপ, আর সিঙ্ক চালু থাকলে ট্র্যাকার। ইমেইল গ্রুপের কেউ দেখতে পায় না।';

  @override
  String get accountGoogleTitle => 'Google দিয়ে সাইন ইন';

  @override
  String get accountGoogleBody =>
      'ফোন বদলালেও আপনার গ্রুপ থাকবে, আর চাইলে একাধিক ফোনে ট্র্যাকার মিলিয়ে রাখতে পারবেন।';

  @override
  String get accountGoogleButton => 'Google দিয়ে এগিয়ে যান';

  @override
  String get accountGoogleSignedIn => 'Google অ্যাকাউন্ট';

  @override
  String get accountGoogleFailed =>
      'সাইন ইন হয়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।';

  @override
  String get accountGoogleConflict =>
      'এই Google অ্যাকাউন্ট আগে অন্য ফোনে ব্যবহার হয়েছে। আগে এই ফোনের গ্রুপগুলো ছাড়ুন, তারপর সাইন ইন করে আবার যোগ দিন।';

  @override
  String get accountSignOut => 'সাইন আউট';

  @override
  String get accountSignOutTitle => 'সাইন আউট করবেন?';

  @override
  String get accountSignOutBody =>
      'এই ফোনে আপনার গ্রুপ দেখা যাবে না, ট্র্যাকারও সিঙ্ক হবে না। অনলাইনের তথ্য থাকবে; আবার সাইন ইন করলে ফিরে পাবেন। এই ফোনের ট্র্যাকার থেকে যাবে।';

  @override
  String get accountSignOutFailed => 'সাইন আউট হয়নি। আবার চেষ্টা করুন।';

  @override
  String get trackerSyncTitle => 'ট্র্যাকার সিঙ্ক';

  @override
  String get trackerSyncOff => 'বন্ধ · তথ্য শুধু এই ফোনে';

  @override
  String get trackerSyncOn => 'সব সিঙ্ক হয়েছে';

  @override
  String get trackerSyncBusy => 'সিঙ্ক হচ্ছে…';

  @override
  String get trackerSyncWaiting =>
      'এখনো সিঙ্ক হয়নি; ইন্টারনেট পেলে আবার চেষ্টা হবে';

  @override
  String get trackerSyncPaused => 'সিঙ্ক এখন বন্ধ আছে; টিক এই ফোনে জমা হচ্ছে';

  @override
  String get trackerSyncStartTitle => 'ট্র্যাকার সিঙ্ক চালু করবেন?';

  @override
  String get trackerSyncStartBody =>
      'এই ফোনে দেওয়া টিকগুলো (রোজা, নামাজ, তারাবীহ, কুরআন) আপনার অ্যাকাউন্টে অনলাইনে জমা হবে। যে ফোনে সাইন ইন করে সিঙ্ক চালু করবেন, সেখানেও দেখা যাবে। অ্যাপের আর কোনো ব্যবহারকারী তা দেখতে পাবেন না।\n\nযেকোনো সময় বন্ধ করতে পারবেন; তখন অনলাইন কপি মুছে যাবে।';

  @override
  String get trackerSyncStart => 'চালু করুন';

  @override
  String get trackerSyncStopTitle => 'ট্র্যাকার সিঙ্ক বন্ধ করবেন?';

  @override
  String get trackerSyncStopBody =>
      'আপনার সব ফোনে সিঙ্ক বন্ধ হবে এবং অনলাইন কপি মুছে যাবে। ফোনে দেওয়া টিকগুলো থেকে যাবে।';

  @override
  String get trackerSyncStop => 'বন্ধ করুন';

  @override
  String get trackerSyncFailed =>
      'কাজটি হয়নি। ইন্টারনেট দেখে আবার চেষ্টা করুন।';

  @override
  String get trackerSyncedNote => 'আপনার অ্যাকাউন্টে সিঙ্ক হয়';

  @override
  String get moreFooterSync =>
      'বিজ্ঞাপনমুক্ত · আপনি না চাইলে কিছু অনলাইনে যায় না';

  @override
  String get announcementClose => 'ঘোষণা সরান';

  @override
  String get androidAppTitle => 'অ্যান্ড্রয়েড অ্যাপ নিন';

  @override
  String get androidAppBody =>
      'সেহরি, ইফতার ও নামাজের রিমাইন্ডার শুধু অ্যাপেই আছে।';

  @override
  String get homeScreenTitle => 'হোম স্ক্রিনে যোগ করুন';

  @override
  String get homeScreenBody => 'অ্যাপের মতো খুলবে, আপনার হিসাবও মুছে যাবে না।';

  @override
  String get installGuideIntro =>
      'আইফোন বা আইপ্যাডে দ্বীন সাথী অ্যাপের মতো ব্যবহার করতে একবার এই ধাপগুলো নিন।';

  @override
  String get installGuideShare =>
      'ব্রাউজারের শেয়ার বোতামে চাপুন (চারকোনা ঘর থেকে ওপরে তীর)। না দেখলে আগে ••• মেনু খুলুন।';

  @override
  String get installGuideAdd => 'নিচে নেমে \"Add to Home Screen\" বেছে নিন।';

  @override
  String get installGuideConfirm => '\"Add\" চাপুন।';

  @override
  String get installGuideOpen => 'এরপর হোম স্ক্রিনের নতুন আইকন থেকে খুলুন।';

  @override
  String get installGuideNote =>
      'নতুন আইকন থেকে প্রথমবার খুললে ভাষা ও জেলা আবার বেছে নিতে হবে। ব্রাউজারে রাখা টিক ও বুকমার্ক সেখানে যাবে না, তাই শুরুতেই যোগ করে নেওয়া ভালো। ওয়েবে রিমাইন্ডার নেই।';
}
