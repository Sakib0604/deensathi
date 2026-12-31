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

  @override
  String hijriMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Muharram',
      '2': 'Safar',
      '3': 'Rabi al-Awwal',
      '4': 'Rabi al-Thani',
      '5': 'Jumada al-Ula',
      '6': 'Jumada al-Akhirah',
      '7': 'Rajab',
      '8': 'Sha\'ban',
      '9': 'Ramadan',
      '10': 'Shawwal',
      '11': 'Dhu al-Qadah',
      '12': 'Dhu al-Hijjah',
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
    return 'Ramadan $day';
  }

  @override
  String nextPrayerIs(String prayer) {
    return 'Next prayer: $prayer';
  }

  @override
  String changeLocation(String district) {
    return 'Location: $district';
  }

  @override
  String get fullTimetable => 'Full timetable';

  @override
  String ramadanTimetableTitle(String year) {
    return 'Ramadan timetable $year';
  }

  @override
  String districtName(String district) {
    return '$district district';
  }

  @override
  String get ashraMercy => 'Mercy';

  @override
  String get ashraForgiveness => 'Forgiveness';

  @override
  String get ashraSalvation => 'Salvation';

  @override
  String ashraRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String get columnFast => 'Fast';

  @override
  String get columnDate => 'Date';

  @override
  String get columnSehri => 'Sehri';

  @override
  String get moonSightingNote =>
      'Ramadan may start a day earlier or later depending on the moon sighting. The timetable updates itself once it is announced.';

  @override
  String timeWithPeriod(String time, String period) {
    return '$time $period';
  }

  @override
  String get periodAm => 'AM';

  @override
  String get periodPm => 'PM';

  @override
  String get periodDawn => 'dawn';

  @override
  String get periodMorning => 'morning';

  @override
  String get periodNoon => 'noon';

  @override
  String get periodAfternoon => 'afternoon';

  @override
  String get periodEvening => 'evening';

  @override
  String get periodNight => 'night';

  @override
  String get today => 'Today';

  @override
  String get khatmTitle => 'Khatm planner';

  @override
  String get khatmGoalOnce => 'Goal: finish the Quran once in Ramadan';

  @override
  String khatmTodayGoal(String day) {
    return 'Today\'s goal · Fast $day';
  }

  @override
  String khatmOfTarget(String target) {
    return '/ $target pages';
  }

  @override
  String khatmRingLabel(String read, String target) {
    return '$read of $target pages read today';
  }

  @override
  String get khatmHowManyToday => 'How many pages today?';

  @override
  String get khatmRemovePage => 'One page less';

  @override
  String get khatmAddPage => 'One page more';

  @override
  String khatmContinueFrom(String juz, String page) {
    return 'Continue from Para $juz, page $page';
  }

  @override
  String get khatmWhole => 'Whole Quran';

  @override
  String khatmPagesProgress(String read, String total) {
    return '$read / $total pages';
  }

  @override
  String khatmDaysLeft(String days) {
    return '$days days left · if you fall behind, the remaining days\' goals adjust by themselves';
  }

  @override
  String get khatmGroupLink => 'Group Khatm with family or friends';

  @override
  String get khatmThirtyDays => '30-day record';

  @override
  String get khatmLegendDone => 'Done';

  @override
  String get khatmLegendShort => 'Fell short';

  @override
  String get khatmLegendUpcoming => 'To come';

  @override
  String khatmFastNumber(String day) {
    return 'Fast $day';
  }

  @override
  String get khatmComplete => 'Alhamdulillah! You\'ve finished the Quran.';

  @override
  String khatmBeforeRamadan(String target) {
    return 'Daily goals start with Ramadan. Reading $target pages a day finishes the Quran in 30 days.';
  }

  @override
  String khatmHomeToday(String target, String juz) {
    return 'Today\'s goal: $target pages · Para $juz';
  }

  @override
  String khatmHomeBefore(String target) {
    return '$target pages a day in Ramadan';
  }

  @override
  String get featureOff => 'This feature is turned off for now';

  @override
  String get quranSearchHint => 'Surah name or number';

  @override
  String get quranLastRead => 'Where you left off';

  @override
  String get quranContinue => 'Continue';

  @override
  String quranSurahAyah(String surah, String ayah) {
    return '$surah · Ayah $ayah';
  }

  @override
  String get quranTabSurah => 'Surah';

  @override
  String get quranTabPara => 'Para';

  @override
  String get quranTabBookmarks => 'Bookmarks';

  @override
  String get quranMeccan => 'Meccan';

  @override
  String get quranMedinan => 'Medinan';

  @override
  String quranSurahMeta(String type, String count) {
    return '$type · $count ayahs';
  }

  @override
  String quranParaName(String number) {
    return 'Para $number';
  }

  @override
  String quranParaStart(String surah, String ayah, String page) {
    return 'Starts: $surah $ayah · page $page';
  }

  @override
  String get quranNoBookmarks =>
      'No bookmarks yet. Tap the bookmark icon on an ayah to save it.';

  @override
  String get quranNoSurahFound => 'No surah found';

  @override
  String quranReaderSubtitle(String number, String type, String count) {
    return 'Surah $number · $type · $count ayahs';
  }

  @override
  String get quranTranslation => 'Translation';

  @override
  String get quranTextSettings => 'Text size and translation';

  @override
  String get quranTextSize => 'Text size';

  @override
  String get quranSmaller => 'Smaller';

  @override
  String get quranLarger => 'Larger';

  @override
  String get quranChooseTranslation => 'Choose translation';

  @override
  String quranTranslationVersion(String publisher, String version) {
    return '$publisher · version $version';
  }

  @override
  String get quranLastReadMarker => 'Last read';

  @override
  String get quranBookmarkAdd => 'Bookmark this ayah';

  @override
  String get quranBookmarkRemove => 'Remove bookmark';

  @override
  String get quranFootnotes => 'Footnotes';

  @override
  String quranAyahNumber(String number) {
    return 'Ayah $number';
  }

  @override
  String get quranSajda => 'Sajda';

  @override
  String get moreQibla => 'Qibla';

  @override
  String get moreTasbih => 'Tasbih';

  @override
  String get moreTimetable => 'Ramadan timetable';

  @override
  String get moreZakat => 'Zakat calculator';

  @override
  String get moreSettings => 'Settings';

  @override
  String get moreGroupKhatm => 'Group Khatm';

  @override
  String get moreAccount => 'Account & sync';

  @override
  String get moreSources => 'Sources & privacy';

  @override
  String get moreSoon => 'Soon';

  @override
  String get moreFooter => 'Ad-free · your data stays on this phone';

  @override
  String get settingsPrayerSection => 'Prayer times';

  @override
  String get settingsLocation => 'Location';

  @override
  String get settingsMethod => 'Calculation method';

  @override
  String get settingsMadhab => 'Asr madhab';

  @override
  String get settingsAdjust => 'Adjust times (minutes)';

  @override
  String get settingsAdjustAuto => 'Automatic';

  @override
  String get settingsAdjustCustom => 'Adjusted';

  @override
  String get settingsAppSection => 'App';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get methodKarachi => 'Karachi (University of Islamic Sciences)';

  @override
  String get methodKarachiHint => 'Bangladesh, India, Pakistan · recommended';

  @override
  String get methodMwl => 'Muslim World League';

  @override
  String get methodMwlHint => 'Europe and other regions';

  @override
  String get methodUmmAlQura => 'Umm al-Qura';

  @override
  String get methodUmmAlQuraHint => 'Saudi Arabia';

  @override
  String get methodIsna => 'ISNA';

  @override
  String get methodIsnaHint => 'North America';

  @override
  String get madhabHanafi => 'Hanafi';

  @override
  String get madhabShafi => 'Shafi\'i and others';

  @override
  String get prayerSettingsTitle => 'Prayer time calculation';

  @override
  String prayerCalibrated(String district) {
    return 'Matched to the Islamic Foundation timetable for $district';
  }

  @override
  String get prayerAdjustTitle => 'Adjust by hand (minutes)';

  @override
  String get prayerAdjustHint =>
      'Only change these if your local mosque\'s times differ.';

  @override
  String prayerAdjustLess(String prayer) {
    return '$prayer one minute earlier';
  }

  @override
  String prayerAdjustMore(String prayer) {
    return '$prayer one minute later';
  }

  @override
  String locationSaved(String district) {
    return 'Prayer times now follow $district.';
  }

  @override
  String get save => 'Save';

  @override
  String get sourcesTitle => 'Sources & about';

  @override
  String get sourcesQuranArabic => 'Quran Arabic text';

  @override
  String get sourcesTanzil => 'Tanzil Project · CC BY 3.0 · unchanged';

  @override
  String get sourcesBanglaTranslations => 'Bangla translations';

  @override
  String get sourcesEnglishTranslation => 'English translation';

  @override
  String sourcesTranslationLine(String publisher, String version) {
    return '$publisher · QuranEnc.com · version $version';
  }

  @override
  String get sourcesReportErrors =>
      'Found a mistake in a translation? Tell QuranEnc';

  @override
  String get sourcesPrayerTimes => 'Prayer times';

  @override
  String get sourcesPrayerTimesBody =>
      'Astronomical calculation (adhan_dart, MIT), matched in Bangladesh to the Islamic Foundation\'s district timetables.';

  @override
  String get sourcesDistricts => 'District locations';

  @override
  String get sourcesDistrictsBody => 'bangladesh-geocode by Nuhil Mehdy (MIT).';

  @override
  String get sourcesPrivacy => 'Privacy policy';

  @override
  String get sourcesLicenses => 'Open-source licences';

  @override
  String get sourcesFooter => 'Deen Sathi · ad-free';

  @override
  String get methodKarachiShort => 'Karachi';

  @override
  String get sourcesTanzilTitle => 'Tanzil Quran Text (Uthmani)';

  @override
  String get linkOpenFailed => 'Couldn\'t open the link. Copy it instead.';

  @override
  String get trackerPrivateNote => 'Saved only on this phone';

  @override
  String trackerBeforeRamadan(String date) {
    return 'Ramadan starts on $date. From then you can keep track of your fasts, prayers, taraweeh and Quran reading here.';
  }

  @override
  String trackerTodayProgress(String day) {
    return 'Fast $day · today\'s progress';
  }

  @override
  String trackerDayProgress(String day) {
    return 'Fast $day · progress';
  }

  @override
  String trackerDoneCount(String done, String total) {
    return '$done / $total done';
  }

  @override
  String get trackerStreak => 'day streak';

  @override
  String trackerStreakLabel(String days) {
    return 'Fasting streak: $days days';
  }

  @override
  String trackerDayCell(String weekday, String day) {
    return '$weekday, fast $day';
  }

  @override
  String get trackerFast => 'Fast';

  @override
  String get trackerTaraweeh => 'Taraweeh';

  @override
  String get trackerQuran => 'Quran reading';

  @override
  String get duasCategoryRamadan => 'Ramadan';

  @override
  String get duasCategoryMorningEvening => 'Morning & evening';

  @override
  String get duasCategoryPrayer => 'Prayer';

  @override
  String get duasCategoryDaily => 'Daily';

  @override
  String get duasPronunciation => 'Pronunciation';

  @override
  String get duasMeaning => 'Meaning';

  @override
  String duasSource(String source) {
    return 'Source: $source';
  }

  @override
  String get duasCopy => 'Copy';

  @override
  String get duasCopied => 'Dua copied';

  @override
  String get tasbihReset => 'Start again from zero';

  @override
  String get tasbihSubhanallah => 'Subhanallah';

  @override
  String get tasbihAlhamdulillah => 'Alhamdulillah';

  @override
  String get tasbihAllahuAkbar => 'Allahu Akbar';

  @override
  String get tasbihSubhanallahMeaning => 'Glory be to Allah';

  @override
  String get tasbihAlhamdulillahMeaning => 'All praise is for Allah';

  @override
  String get tasbihAllahuAkbarMeaning => 'Allah is the Greatest';

  @override
  String tasbihOfTarget(String target) {
    return '/ $target';
  }

  @override
  String get tasbihDone => 'Done';

  @override
  String tasbihTapLabel(String dhikr, String count) {
    return 'Count $dhikr, now $count';
  }

  @override
  String get tasbihHint => 'Tap anywhere · a light vibration on each tap';

  @override
  String get tasbihTodayTotal => 'Today in total';

  @override
  String tasbihTimes(String count) {
    return '$count times';
  }

  @override
  String qiblaFrom(String district) {
    return 'Qibla direction from $district';
  }

  @override
  String get qiblaFacing => 'You are facing the Qibla';

  @override
  String get qiblaTurnLeft => 'Turn left';

  @override
  String get qiblaTurnRight => 'Turn right';

  @override
  String get qiblaAngle => 'Qibla angle';

  @override
  String get qiblaDirection => 'Direction';

  @override
  String qiblaDegrees(String degrees) {
    return '$degrees°';
  }

  @override
  String qiblaDistance(String km) {
    return 'Makkah is about $km km away';
  }

  @override
  String qiblaCompassLabel(String degrees) {
    return 'Compass: the Qibla is $degrees degrees from north';
  }

  @override
  String get qiblaCalibrateTip =>
      'Hold the phone flat. If the direction looks wrong, move the phone in a figure 8 a few times. Keep away from magnets and metal.';

  @override
  String qiblaNoCompass(String degrees) {
    return 'There is no compass here, so north is at the top of the picture. Find north with a compass or the sun, then turn $degrees° clockwise from north to face the Qibla.';
  }

  @override
  String get compassN => 'N';

  @override
  String get compassE => 'E';

  @override
  String get compassS => 'S';

  @override
  String get compassW => 'W';

  @override
  String get directionNorth => 'North';

  @override
  String get directionNorthEast => 'North-east';

  @override
  String get directionEast => 'East';

  @override
  String get directionSouthEast => 'South-east';

  @override
  String get directionSouth => 'South';

  @override
  String get directionSouthWest => 'South-west';

  @override
  String get directionWest => 'West';

  @override
  String get directionNorthWest => 'North-west';

  @override
  String get reminderChannelFasting => 'Sehri & Iftar';

  @override
  String get reminderChannelPrayer => 'Prayer times';

  @override
  String reminderSehriTitle(String minutes) {
    return '$minutes minutes left for Sehri';
  }

  @override
  String reminderSehriBody(String time, String place) {
    return 'Sehri ends at $time · $place';
  }

  @override
  String reminderIftarTitle(String minutes) {
    return '$minutes minutes to Iftar';
  }

  @override
  String reminderIftarBody(String time, String place) {
    return 'Iftar at $time · $place';
  }

  @override
  String reminderPrayerTitle(String prayer) {
    return 'Time for $prayer';
  }

  @override
  String reminderPrayerBody(String time, String place) {
    return '$time · $place';
  }

  @override
  String get settingsRemindersSection => 'Reminders';

  @override
  String get settingsReminderSehri => 'Sehri reminder';

  @override
  String settingsReminderSehriSub(String minutes) {
    return '$minutes minutes before it ends';
  }

  @override
  String get settingsReminderIftar => 'Iftar reminder';

  @override
  String settingsReminderIftarSub(String minutes) {
    return '$minutes minutes before Iftar';
  }

  @override
  String get settingsReminderPrayers => 'Prayer times';

  @override
  String get settingsReminderPrayersSub =>
      'A notification when each prayer time starts';

  @override
  String get settingsReminderDenied =>
      'Notifications aren\'t allowed. Turn them on in your phone\'s settings.';

  @override
  String get settingsExactAlarmNotice =>
      'Allow \"Alarms & reminders\" so reminders come on time; otherwise they may be a few minutes late.';

  @override
  String get settingsExactAlarmAllow => 'Allow';

  @override
  String get settingsBatteryNotice =>
      'On some phones, battery saving stops reminders.';

  @override
  String get settingsBatteryHelpLink => 'See how to fix it';

  @override
  String get batteryHelpTitle => 'Getting reminders reliably';

  @override
  String get batteryHelpIntro =>
      'Many phones block notifications from closed apps to save battery. Do these steps once.';

  @override
  String get batteryHelpStepBattery =>
      'Settings › Apps › Deen Sathi › Battery: choose \"Unrestricted\".';

  @override
  String get batteryHelpStepXiaomi =>
      'Xiaomi/Redmi/Poco: turn on \"Autostart\" in App info and set Battery saver to \"No restrictions\".';

  @override
  String get batteryHelpStepSamsung =>
      'Samsung: Settings › Battery › Background usage limits: add Deen Sathi to \"Never sleeping apps\".';

  @override
  String get batteryHelpStepOther =>
      'Oppo/Vivo/Realme: turn on \"Auto launch\" and \"Allow background activity\" in App info.';

  @override
  String get batteryHelpStepExact =>
      'Keep Deen Sathi\'s \"Alarms & reminders\" permission on.';

  @override
  String get batteryHelpOpenApp =>
      'Reminders are refreshed every time you open the app, so open it now and then.';

  @override
  String get lastNightsTitle => 'The last ten nights';

  @override
  String lastNightsTonight(String night) {
    return 'Tonight is night $night of Ramadan';
  }

  @override
  String get lastNightsOdd => 'Odd night';

  @override
  String get lastNightsHint =>
      'Look for Laylatul Qadr in the odd nights of the last ten nights of Ramadan. (Sahih al-Bukhari 2017)';

  @override
  String lastNightsNight(String night) {
    return 'Night $night';
  }

  @override
  String get lastNightsDua => 'Dua for Laylatul Qadr';

  @override
  String widgetNext(String prayer) {
    return 'Next: $prayer';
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
  String get widgetOpenApp => 'Open the app to update the times';

  @override
  String get announcementChannel => 'Announcements';

  @override
  String get settingsPrivacySection => 'Privacy';

  @override
  String get settingsCrashReports => 'Send crash reports';

  @override
  String get settingsCrashReportsSub =>
      'Helps us find and fix crashes. Your district, tracker and Quran reading aren\'t included.';

  @override
  String get cancel => 'Cancel';

  @override
  String get errorNotAllowed =>
      'This isn\'t allowed now. Check the group and try again.';

  @override
  String get groupSubtitle => '30 juz, read together';

  @override
  String groupMembers(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String groupDaysLeft(int count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get groupLastDay => 'Last day today';

  @override
  String get groupOverdue => 'Time is up';

  @override
  String get groupCompletedPill => 'Complete';

  @override
  String get groupArchivedPill => 'Archived';

  @override
  String get groupPrivacy =>
      'Groups open by invitation only. Nobody can find one without its code.';

  @override
  String get groupEmptyTitle => 'Finish the Quran together';

  @override
  String get groupEmptyBody =>
      'Share the 30 juz with family or friends. Everyone reads their part, and you see the progress together.';

  @override
  String get groupNew => 'Create a group';

  @override
  String get groupJoinWithCode => 'Join with a code';

  @override
  String get groupYourName => 'Your name in groups';

  @override
  String get groupBlocked =>
      'You can\'t create or join groups now. You can still leave the ones you are in.';

  @override
  String get groupGone => 'This group is no longer available to you.';

  @override
  String get groupForget => 'Remove from my list';

  @override
  String get groupNameSheetTitle => 'What should the group call you?';

  @override
  String get groupDisplayName => 'Display name';

  @override
  String get groupDisplayNameHint => 'For example: Rafi';

  @override
  String get groupDisplayNameHelper => 'Only members of your groups see it.';

  @override
  String get groupPhoneOnly =>
      'No email or phone number needed. Your groups are tied to this phone: if you delete the app, you lose access to them.';

  @override
  String groupNameInvalid(String max) {
    return 'Write a name of up to $max characters.';
  }

  @override
  String get groupContinue => 'Continue';

  @override
  String get groupName => 'Group name';

  @override
  String get groupNameHint => 'For example: Our family';

  @override
  String get groupSplitTitle => 'Sharing the juz';

  @override
  String get groupSplitChoose => 'Members choose';

  @override
  String get groupSplitChooseSub => 'Everyone takes the juz they want';

  @override
  String get groupSplitEven => 'Split evenly';

  @override
  String get groupSplitEvenSub => 'You share them out once everyone has joined';

  @override
  String get groupDeadlineTitle => 'Finish within';

  @override
  String get groupDeadlineTen => '10 days';

  @override
  String get groupDeadlineTwenty => '20 days';

  @override
  String get groupDeadlineRamadan => 'Within Ramadan';

  @override
  String get groupDeadlineKeep => 'Keep the current date';

  @override
  String groupUntil(String date) {
    return 'Until $date';
  }

  @override
  String get groupMaxMembers => 'Most members';

  @override
  String get groupCreate => 'Create group';

  @override
  String get groupSettings => 'Group settings';

  @override
  String get groupJoinTitle => 'Join a group';

  @override
  String get groupJoinBody =>
      'Ask someone in the group for its invite link or code, then paste it here.';

  @override
  String get groupInviteCode => 'Invite code';

  @override
  String get groupPaste => 'Paste';

  @override
  String get groupJoin => 'Join';

  @override
  String get groupCodeWrong =>
      'This code doesn\'t work. It may have been replaced; ask for the newest one.';

  @override
  String get groupFullOrClosed =>
      'You can\'t join: the group is full or closed.';

  @override
  String groupLimitReached(String groups, String owned) {
    return 'You have reached the limit: $groups groups, $owned of them your own.';
  }

  @override
  String get groupConflict =>
      'The group has changed since. Here is the newest state.';

  @override
  String get groupProgress => 'Group progress';

  @override
  String groupJuzDone(String done, String total) {
    return '$done / $total juz done';
  }

  @override
  String groupRound(String number) {
    return 'Khatm $number';
  }

  @override
  String get groupLegendDone => 'Done';

  @override
  String get groupLegendMine => 'Mine';

  @override
  String get groupLegendTaken => 'Taken';

  @override
  String get groupLegendFree => 'Free';

  @override
  String get groupMe => 'Me';

  @override
  String groupJuz(String number) {
    return 'Juz $number';
  }

  @override
  String groupJuzLabel(String number, String state) {
    return 'Juz $number, $state';
  }

  @override
  String groupJuzTakenBy(String name) {
    return '$name is reading it';
  }

  @override
  String groupJuzDoneBy(String name) {
    return '$name has read it';
  }

  @override
  String get groupJuzMine => 'It\'s yours to read';

  @override
  String get groupJuzMineDone => 'You have read it';

  @override
  String get groupJuzFree => 'Nobody has taken it yet';

  @override
  String get groupTake => 'I\'ll read it';

  @override
  String get groupMarkDone => 'Mark as read';

  @override
  String get groupUndoDone => 'Not read yet';

  @override
  String get groupRelease => 'Give it back';

  @override
  String get groupReleaseOther => 'Take it back';

  @override
  String get groupAssign => 'Give to a member';

  @override
  String groupAssignTitle(String number) {
    return 'Who reads juz $number?';
  }

  @override
  String groupYourJuz(String list) {
    return 'Your juz: $list';
  }

  @override
  String get groupYourJuzSub => 'Tell the group when you finish one';

  @override
  String groupFinishJuz(String number) {
    return 'Juz $number read';
  }

  @override
  String get groupPickHint => 'Tap a free juz to take it';

  @override
  String get groupMembersTitle => 'Members';

  @override
  String groupMemberStats(String done, String total) {
    return '$done of $total juz read';
  }

  @override
  String get groupMemberNoJuz => 'No juz yet';

  @override
  String get groupOwner => 'Owner';

  @override
  String get groupInvite => 'Invite';

  @override
  String get groupInviteBody =>
      'Send the link to the people you want in the group. They can also type in the code. Anyone who has either can join.';

  @override
  String get groupCopyCode => 'Copy code';

  @override
  String get groupCodeCopied => 'Code copied';

  @override
  String get groupNewCode => 'Make a new code';

  @override
  String get groupNewCodeBody =>
      'The old code stops working. Members stay in the group.';

  @override
  String get groupNewCodeDone => 'New code ready';

  @override
  String get groupMore => 'More options';

  @override
  String get groupSplitNow => 'Split evenly now';

  @override
  String groupSplitNowBody(String number) {
    return 'The juz not read yet are shared out again among $number members.';
  }

  @override
  String get groupSplitCard => 'Has everyone joined? Share out the juz.';

  @override
  String get groupLeave => 'Leave group';

  @override
  String get groupLeaveBody =>
      'Your unread juz become free. What you have read stays.';

  @override
  String groupLeaveOwnerBody(String name) {
    return 'Your unread juz become free, and $name becomes the owner.';
  }

  @override
  String get groupLeaveLastBody =>
      'You are the only member, so the group will be deleted.';

  @override
  String get groupDelete => 'Delete group';

  @override
  String get groupDeleteBody =>
      'The group and its progress are deleted for everyone. This can\'t be undone.';

  @override
  String get groupHandOver => 'Make owner';

  @override
  String groupHandOverBody(String name) {
    return '$name becomes the owner, and you stay as a member.';
  }

  @override
  String get groupRemove => 'Remove from group';

  @override
  String groupRemoveBody(String name) {
    return '$name\'s unread juz become free. The invite code changes too, so codes you already sent stop working.';
  }

  @override
  String get groupCompleteTitle => 'Alhamdulillah, the khatm is complete';

  @override
  String get groupCompleteBody => 'All 30 juz have been read.';

  @override
  String get groupNextRound => 'Start another khatm';

  @override
  String get groupArchivedNotice =>
      'This group is archived. You can look, but not change anything.';

  @override
  String get moreFooterOnline => 'Ad-free · only Group Khatm goes online';

  @override
  String get copyFailed =>
      'Couldn\'t copy. Press and hold the text to copy it.';

  @override
  String get pasteFailed => 'Couldn\'t paste. Press and hold the box to paste.';

  @override
  String get groupReport => 'Report';

  @override
  String get groupReportGroup => 'Report group';

  @override
  String groupReportTitle(String name) {
    return 'Report $name';
  }

  @override
  String get groupReportBody =>
      'What is wrong? The Deen Sathi team sees your report. The group isn\'t told who sent it.';

  @override
  String get groupReportName => 'Offensive name';

  @override
  String get groupReportBehaviour => 'Bad behaviour';

  @override
  String get groupReportSpam => 'Spam or advertising';

  @override
  String get groupReportOther => 'Something else';

  @override
  String get groupReportSend => 'Send report';

  @override
  String get groupReportDone => 'Report sent. Thank you.';

  @override
  String get groupReportRefused =>
      'The report wasn\'t sent. You may have reported this before; one report is enough.';

  @override
  String get groupHiddenMember => 'Hidden member';

  @override
  String get groupHide => 'Hide name';

  @override
  String get groupHideDone => 'Name hidden, only on your phone.';

  @override
  String get groupShow => 'Show name';

  @override
  String get groupCopyLink => 'Copy invite link';

  @override
  String get groupLinkCopied => 'Link copied';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountNone =>
      'You have no online account. Prayer times, the Quran and the tracker don\'t need one. One is made only when you use an online feature such as Group Khatm.';

  @override
  String accountGroups(int count, String shown) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $shown groups',
      one: 'In $shown group',
      zero: 'In no group',
    );
    return '$_temp0';
  }

  @override
  String get accountAbout =>
      'This account is only for Group Khatm and belongs to this phone. It holds the name you chose and the groups you are in.';

  @override
  String get accountDelete => 'Delete account';

  @override
  String get accountDeleteTitle => 'Delete your account?';

  @override
  String get accountDeleteBody =>
      'You leave all your groups and your name is deleted. Groups you run pass to the longest-standing member; if you are the only member, the group is deleted. Juz you have finished still count for the group, without your name. If tracker sync is on, the online copy is deleted too. This can\'t be undone.\n\nThe tracker, bookmarks and settings on this phone stay.';

  @override
  String get accountDeleted => 'Account deleted';

  @override
  String get accountDeleteFailed =>
      'Not everything was deleted. Check your internet and try again.';

  @override
  String get accountDeleteBlocked =>
      'You are out of all groups. Your account was blocked, so write to us to delete the rest; the address is in the privacy policy.';

  @override
  String get accountAboutGoogle =>
      'This account holds your Google email, your Group Khatm name and groups and, if sync is on, your tracker. Nobody in your groups can see the email.';

  @override
  String get accountGoogleTitle => 'Sign in with Google';

  @override
  String get accountGoogleBody =>
      'Keep your groups when you change phones and, if you like, keep the tracker the same on more than one phone.';

  @override
  String get accountGoogleButton => 'Continue with Google';

  @override
  String get accountGoogleSignedIn => 'Google account';

  @override
  String get accountGoogleFailed =>
      'Sign-in didn\'t work. Check your internet and try again.';

  @override
  String get accountGoogleConflict =>
      'This Google account is already used on another phone. Leave the groups on this phone first, then sign in and join them again.';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignOutTitle => 'Sign out?';

  @override
  String get accountSignOutBody =>
      'This phone no longer shows your groups or syncs the tracker. What is online stays, and comes back when you sign in again. The tracker on this phone stays.';

  @override
  String get accountSignOutFailed => 'Sign-out didn\'t work. Try again.';

  @override
  String get trackerSyncTitle => 'Tracker sync';

  @override
  String get trackerSyncOff => 'Off · saved only on this phone';

  @override
  String get trackerSyncOn => 'Everything is synced';

  @override
  String get trackerSyncBusy => 'Syncing…';

  @override
  String get trackerSyncWaiting =>
      'Not synced yet; tries again when there is internet';

  @override
  String get trackerSyncPaused =>
      'Sync is unavailable now; ticks are kept on this phone';

  @override
  String get trackerSyncStartTitle => 'Switch on tracker sync?';

  @override
  String get trackerSyncStartBody =>
      'The ticks on this phone (fast, prayers, taraweeh, Quran) are saved online in your account. They also appear on any phone where you sign in and switch sync on. No other user of the app can see them.\n\nYou can switch it off at any time; the online copy is then deleted.';

  @override
  String get trackerSyncStart => 'Switch on';

  @override
  String get trackerSyncStopTitle => 'Switch off tracker sync?';

  @override
  String get trackerSyncStopBody =>
      'Sync stops on all your phones and the online copy is deleted. The ticks on the phones stay.';

  @override
  String get trackerSyncStop => 'Switch off';

  @override
  String get trackerSyncFailed =>
      'That didn\'t work. Check your internet and try again.';

  @override
  String get trackerSyncedNote => 'Synced with your account';

  @override
  String get moreFooterSync =>
      'Ad-free · nothing personal goes online unless you choose it';

  @override
  String get announcementClose => 'Hide this message';

  @override
  String get androidAppTitle => 'Get the Android app';

  @override
  String get androidAppBody =>
      'Only the app has Sehri, Iftar and prayer reminders.';

  @override
  String get homeScreenTitle => 'Add to your home screen';

  @override
  String get homeScreenBody => 'Opens like an app and keeps your records safe.';

  @override
  String get installGuideIntro =>
      'To use Deen Sathi like an app on an iPhone or iPad, do this once.';

  @override
  String get installGuideShare =>
      'Tap the browser\'s Share button (a square with an arrow pointing up). If you don\'t see it, open the ••• menu first.';

  @override
  String get installGuideAdd =>
      'Scroll down and choose \"Add to Home Screen\".';

  @override
  String get installGuideConfirm => 'Tap \"Add\".';

  @override
  String get installGuideOpen =>
      'From now on, open it with the new icon on your home screen.';

  @override
  String get installGuideNote =>
      'The first time you open the new icon, choose your language and district again. Ticks and bookmarks made in the browser don\'t move there, so it\'s best to add it early. The web version has no reminders.';
}
