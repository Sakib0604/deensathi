import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Deen Sathi'**
  String get appName;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get tabQuran;

  /// No description provided for @tabTracker.
  ///
  /// In en, this message translates to:
  /// **'Tracker'**
  String get tabTracker;

  /// No description provided for @tabDuas.
  ///
  /// In en, this message translates to:
  /// **'Duas'**
  String get tabDuas;

  /// No description provided for @tabMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tabMore;

  /// No description provided for @sehriEnds.
  ///
  /// In en, this message translates to:
  /// **'Sehri ends'**
  String get sehriEnds;

  /// No description provided for @iftar.
  ///
  /// In en, this message translates to:
  /// **'Iftar'**
  String get iftar;

  /// No description provided for @timeUntilIftar.
  ///
  /// In en, this message translates to:
  /// **'Time until Iftar'**
  String get timeUntilIftar;

  /// No description provided for @timeUntilSehri.
  ///
  /// In en, this message translates to:
  /// **'Time until Sehri ends'**
  String get timeUntilSehri;

  /// No description provided for @todaysPrayers.
  ///
  /// In en, this message translates to:
  /// **'Today\'s prayers'**
  String get todaysPrayers;

  /// No description provided for @prayerFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get prayerIsha;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @errorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get errorNoInternet;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'This is taking too long. Try again.'**
  String get errorTimeout;

  /// No description provided for @errorServerBusy.
  ///
  /// In en, this message translates to:
  /// **'It\'s very busy right now. Try again in a little while.'**
  String get errorServerBusy;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorGeneric;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @onboardingProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingProgress(String current, String total);

  /// No description provided for @welcomeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Assalamu Alaikum'**
  String get welcomeGreeting;

  /// No description provided for @chooseLanguagePrompt.
  ///
  /// In en, this message translates to:
  /// **'ভাষা বেছে নিন · Choose your language'**
  String get chooseLanguagePrompt;

  /// No description provided for @languageBangla.
  ///
  /// In en, this message translates to:
  /// **'বাংলা'**
  String get languageBangla;

  /// No description provided for @languageBanglaHint.
  ///
  /// In en, this message translates to:
  /// **'পুরো অ্যাপ বাংলায়'**
  String get languageBanglaHint;

  /// No description provided for @languageBanglaInitial.
  ///
  /// In en, this message translates to:
  /// **'অ'**
  String get languageBanglaInitial;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageEnglishHint.
  ///
  /// In en, this message translates to:
  /// **'Whole app in English'**
  String get languageEnglishHint;

  /// No description provided for @languageEnglishInitial.
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get languageEnglishInitial;

  /// No description provided for @changeLaterInSettings.
  ///
  /// In en, this message translates to:
  /// **'You can change this later in Settings'**
  String get changeLaterInSettings;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @chooseAreaTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your area'**
  String get chooseAreaTitle;

  /// No description provided for @chooseAreaBody.
  ///
  /// In en, this message translates to:
  /// **'We need your district to show accurate Sehri, Iftar and prayer times.'**
  String get chooseAreaBody;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use current location'**
  String get useCurrentLocation;

  /// No description provided for @orSearchDistrict.
  ///
  /// In en, this message translates to:
  /// **'or search for your district'**
  String get orSearchDistrict;

  /// No description provided for @locationFound.
  ///
  /// In en, this message translates to:
  /// **'Your district: {district}'**
  String locationFound(String district);

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission wasn\'t given. Choose your district below.'**
  String get locationDenied;

  /// No description provided for @locationDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off. Turn it on, or choose your district below.'**
  String get locationDisabled;

  /// No description provided for @locationOutsideBangladesh.
  ///
  /// In en, this message translates to:
  /// **'You seem to be outside Bangladesh. For now, choose a district below.'**
  String get locationOutsideBangladesh;

  /// No description provided for @locationFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location. Try again or choose your district below.'**
  String get locationFailed;

  /// No description provided for @districtSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'District name'**
  String get districtSearchLabel;

  /// No description provided for @districtSearchHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Dhaka, Sylhet'**
  String get districtSearchHint;

  /// No description provided for @noDistrictFound.
  ///
  /// In en, this message translates to:
  /// **'No district found'**
  String get noDistrictFound;

  /// No description provided for @locationPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your location stays on this phone. We never send it anywhere.'**
  String get locationPrivacy;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Never miss Sehri or Iftar'**
  String get remindersTitle;

  /// No description provided for @remindersBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders work without internet. You can change when they come in Settings.'**
  String get remindersBody;

  /// No description provided for @reminderBeforeSehri.
  ///
  /// In en, this message translates to:
  /// **'30 minutes before Sehri ends'**
  String get reminderBeforeSehri;

  /// No description provided for @reminderBeforeIftar.
  ///
  /// In en, this message translates to:
  /// **'10 minutes before Iftar'**
  String get reminderBeforeIftar;

  /// No description provided for @reminderPrayers.
  ///
  /// In en, this message translates to:
  /// **'Five daily prayers (optional)'**
  String get reminderPrayers;

  /// No description provided for @enableReminders.
  ///
  /// In en, this message translates to:
  /// **'Turn on reminders'**
  String get enableReminders;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @hijriMonth.
  ///
  /// In en, this message translates to:
  /// **'{month, select, 1{Muharram} 2{Safar} 3{Rabi al-Awwal} 4{Rabi al-Thani} 5{Jumada al-Ula} 6{Jumada al-Akhirah} 7{Rajab} 8{Sha\'ban} 9{Ramadan} 10{Shawwal} 11{Dhu al-Qadah} 12{Dhu al-Hijjah} other{}}'**
  String hijriMonth(String month);

  /// No description provided for @hijriDate.
  ///
  /// In en, this message translates to:
  /// **'{day} {month} {year}'**
  String hijriDate(String day, String month, String year);

  /// No description provided for @ramadanDay.
  ///
  /// In en, this message translates to:
  /// **'Ramadan {day}'**
  String ramadanDay(String day);

  /// No description provided for @nextPrayerIs.
  ///
  /// In en, this message translates to:
  /// **'Next prayer: {prayer}'**
  String nextPrayerIs(String prayer);

  /// No description provided for @changeLocation.
  ///
  /// In en, this message translates to:
  /// **'Location: {district}'**
  String changeLocation(String district);

  /// No description provided for @fullTimetable.
  ///
  /// In en, this message translates to:
  /// **'Full timetable'**
  String get fullTimetable;

  /// No description provided for @ramadanTimetableTitle.
  ///
  /// In en, this message translates to:
  /// **'Ramadan timetable {year}'**
  String ramadanTimetableTitle(String year);

  /// No description provided for @districtName.
  ///
  /// In en, this message translates to:
  /// **'{district} district'**
  String districtName(String district);

  /// No description provided for @ashraMercy.
  ///
  /// In en, this message translates to:
  /// **'Mercy'**
  String get ashraMercy;

  /// No description provided for @ashraForgiveness.
  ///
  /// In en, this message translates to:
  /// **'Forgiveness'**
  String get ashraForgiveness;

  /// No description provided for @ashraSalvation.
  ///
  /// In en, this message translates to:
  /// **'Salvation'**
  String get ashraSalvation;

  /// No description provided for @ashraRange.
  ///
  /// In en, this message translates to:
  /// **'{from}–{to}'**
  String ashraRange(String from, String to);

  /// No description provided for @columnFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get columnFast;

  /// No description provided for @columnDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get columnDate;

  /// No description provided for @columnSehri.
  ///
  /// In en, this message translates to:
  /// **'Sehri'**
  String get columnSehri;

  /// No description provided for @moonSightingNote.
  ///
  /// In en, this message translates to:
  /// **'Ramadan may start a day earlier or later depending on the moon sighting. The timetable updates itself once it is announced.'**
  String get moonSightingNote;

  /// No description provided for @timeWithPeriod.
  ///
  /// In en, this message translates to:
  /// **'{time} {period}'**
  String timeWithPeriod(String time, String period);

  /// No description provided for @periodAm.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get periodAm;

  /// No description provided for @periodPm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get periodPm;

  /// No description provided for @periodDawn.
  ///
  /// In en, this message translates to:
  /// **'dawn'**
  String get periodDawn;

  /// No description provided for @periodMorning.
  ///
  /// In en, this message translates to:
  /// **'morning'**
  String get periodMorning;

  /// No description provided for @periodNoon.
  ///
  /// In en, this message translates to:
  /// **'noon'**
  String get periodNoon;

  /// No description provided for @periodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'afternoon'**
  String get periodAfternoon;

  /// No description provided for @periodEvening.
  ///
  /// In en, this message translates to:
  /// **'evening'**
  String get periodEvening;

  /// No description provided for @periodNight.
  ///
  /// In en, this message translates to:
  /// **'night'**
  String get periodNight;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @khatmTitle.
  ///
  /// In en, this message translates to:
  /// **'Khatm planner'**
  String get khatmTitle;

  /// No description provided for @khatmGoalOnce.
  ///
  /// In en, this message translates to:
  /// **'Goal: finish the Quran once in Ramadan'**
  String get khatmGoalOnce;

  /// No description provided for @khatmTodayGoal.
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal · Fast {day}'**
  String khatmTodayGoal(String day);

  /// No description provided for @khatmOfTarget.
  ///
  /// In en, this message translates to:
  /// **'/ {target} pages'**
  String khatmOfTarget(String target);

  /// No description provided for @khatmRingLabel.
  ///
  /// In en, this message translates to:
  /// **'{read} of {target} pages read today'**
  String khatmRingLabel(String read, String target);

  /// No description provided for @khatmHowManyToday.
  ///
  /// In en, this message translates to:
  /// **'How many pages today?'**
  String get khatmHowManyToday;

  /// No description provided for @khatmRemovePage.
  ///
  /// In en, this message translates to:
  /// **'One page less'**
  String get khatmRemovePage;

  /// No description provided for @khatmAddPage.
  ///
  /// In en, this message translates to:
  /// **'One page more'**
  String get khatmAddPage;

  /// No description provided for @khatmContinueFrom.
  ///
  /// In en, this message translates to:
  /// **'Continue from Para {juz}, page {page}'**
  String khatmContinueFrom(String juz, String page);

  /// No description provided for @khatmWhole.
  ///
  /// In en, this message translates to:
  /// **'Whole Quran'**
  String get khatmWhole;

  /// No description provided for @khatmPagesProgress.
  ///
  /// In en, this message translates to:
  /// **'{read} / {total} pages'**
  String khatmPagesProgress(String read, String total);

  /// No description provided for @khatmDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} days left · if you fall behind, the remaining days\' goals adjust by themselves'**
  String khatmDaysLeft(String days);

  /// No description provided for @khatmGroupLink.
  ///
  /// In en, this message translates to:
  /// **'Group Khatm with family or friends'**
  String get khatmGroupLink;

  /// No description provided for @khatmThirtyDays.
  ///
  /// In en, this message translates to:
  /// **'30-day record'**
  String get khatmThirtyDays;

  /// No description provided for @khatmLegendDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get khatmLegendDone;

  /// No description provided for @khatmLegendShort.
  ///
  /// In en, this message translates to:
  /// **'Fell short'**
  String get khatmLegendShort;

  /// No description provided for @khatmLegendUpcoming.
  ///
  /// In en, this message translates to:
  /// **'To come'**
  String get khatmLegendUpcoming;

  /// No description provided for @khatmFastNumber.
  ///
  /// In en, this message translates to:
  /// **'Fast {day}'**
  String khatmFastNumber(String day);

  /// No description provided for @khatmComplete.
  ///
  /// In en, this message translates to:
  /// **'Alhamdulillah! You\'ve finished the Quran.'**
  String get khatmComplete;

  /// No description provided for @khatmBeforeRamadan.
  ///
  /// In en, this message translates to:
  /// **'Daily goals start with Ramadan. Reading {target} pages a day finishes the Quran in 30 days.'**
  String khatmBeforeRamadan(String target);

  /// No description provided for @khatmHomeToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal: {target} pages · Para {juz}'**
  String khatmHomeToday(String target, String juz);

  /// No description provided for @khatmHomeBefore.
  ///
  /// In en, this message translates to:
  /// **'{target} pages a day in Ramadan'**
  String khatmHomeBefore(String target);

  /// No description provided for @featureOff.
  ///
  /// In en, this message translates to:
  /// **'This feature is turned off for now'**
  String get featureOff;

  /// No description provided for @quranSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Surah name or number'**
  String get quranSearchHint;

  /// No description provided for @quranLastRead.
  ///
  /// In en, this message translates to:
  /// **'Where you left off'**
  String get quranLastRead;

  /// No description provided for @quranContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get quranContinue;

  /// No description provided for @quranSurahAyah.
  ///
  /// In en, this message translates to:
  /// **'{surah} · Ayah {ayah}'**
  String quranSurahAyah(String surah, String ayah);

  /// No description provided for @quranTabSurah.
  ///
  /// In en, this message translates to:
  /// **'Surah'**
  String get quranTabSurah;

  /// No description provided for @quranTabPara.
  ///
  /// In en, this message translates to:
  /// **'Para'**
  String get quranTabPara;

  /// No description provided for @quranTabBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get quranTabBookmarks;

  /// No description provided for @quranMeccan.
  ///
  /// In en, this message translates to:
  /// **'Meccan'**
  String get quranMeccan;

  /// No description provided for @quranMedinan.
  ///
  /// In en, this message translates to:
  /// **'Medinan'**
  String get quranMedinan;

  /// No description provided for @quranSurahMeta.
  ///
  /// In en, this message translates to:
  /// **'{type} · {count} ayahs'**
  String quranSurahMeta(String type, String count);

  /// No description provided for @quranParaName.
  ///
  /// In en, this message translates to:
  /// **'Para {number}'**
  String quranParaName(String number);

  /// No description provided for @quranParaStart.
  ///
  /// In en, this message translates to:
  /// **'Starts: {surah} {ayah} · page {page}'**
  String quranParaStart(String surah, String ayah, String page);

  /// No description provided for @quranNoBookmarks.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks yet. Tap the bookmark icon on an ayah to save it.'**
  String get quranNoBookmarks;

  /// No description provided for @quranNoSurahFound.
  ///
  /// In en, this message translates to:
  /// **'No surah found'**
  String get quranNoSurahFound;

  /// No description provided for @quranReaderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Surah {number} · {type} · {count} ayahs'**
  String quranReaderSubtitle(String number, String type, String count);

  /// No description provided for @quranTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get quranTranslation;

  /// No description provided for @quranTextSettings.
  ///
  /// In en, this message translates to:
  /// **'Text size and translation'**
  String get quranTextSettings;

  /// No description provided for @quranTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get quranTextSize;

  /// No description provided for @quranSmaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller'**
  String get quranSmaller;

  /// No description provided for @quranLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger'**
  String get quranLarger;

  /// No description provided for @quranChooseTranslation.
  ///
  /// In en, this message translates to:
  /// **'Choose translation'**
  String get quranChooseTranslation;

  /// No description provided for @quranTranslationVersion.
  ///
  /// In en, this message translates to:
  /// **'{publisher} · version {version}'**
  String quranTranslationVersion(String publisher, String version);

  /// No description provided for @quranLastReadMarker.
  ///
  /// In en, this message translates to:
  /// **'Last read'**
  String get quranLastReadMarker;

  /// No description provided for @quranBookmarkAdd.
  ///
  /// In en, this message translates to:
  /// **'Bookmark this ayah'**
  String get quranBookmarkAdd;

  /// No description provided for @quranBookmarkRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get quranBookmarkRemove;

  /// No description provided for @quranFootnotes.
  ///
  /// In en, this message translates to:
  /// **'Footnotes'**
  String get quranFootnotes;

  /// No description provided for @quranAyahNumber.
  ///
  /// In en, this message translates to:
  /// **'Ayah {number}'**
  String quranAyahNumber(String number);

  /// No description provided for @quranSajda.
  ///
  /// In en, this message translates to:
  /// **'Sajda'**
  String get quranSajda;

  /// No description provided for @moreQibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get moreQibla;

  /// No description provided for @moreTasbih.
  ///
  /// In en, this message translates to:
  /// **'Tasbih'**
  String get moreTasbih;

  /// No description provided for @moreTimetable.
  ///
  /// In en, this message translates to:
  /// **'Ramadan timetable'**
  String get moreTimetable;

  /// No description provided for @moreZakat.
  ///
  /// In en, this message translates to:
  /// **'Zakat calculator'**
  String get moreZakat;

  /// No description provided for @moreSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get moreSettings;

  /// No description provided for @moreGroupKhatm.
  ///
  /// In en, this message translates to:
  /// **'Group Khatm'**
  String get moreGroupKhatm;

  /// No description provided for @moreAccount.
  ///
  /// In en, this message translates to:
  /// **'Account & sync'**
  String get moreAccount;

  /// No description provided for @moreSources.
  ///
  /// In en, this message translates to:
  /// **'Sources & privacy'**
  String get moreSources;

  /// No description provided for @moreSoon.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get moreSoon;

  /// No description provided for @moreFooter.
  ///
  /// In en, this message translates to:
  /// **'Ad-free · your data stays on this phone'**
  String get moreFooter;

  /// No description provided for @settingsPrayerSection.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get settingsPrayerSection;

  /// No description provided for @settingsLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get settingsLocation;

  /// No description provided for @settingsMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation method'**
  String get settingsMethod;

  /// No description provided for @settingsMadhab.
  ///
  /// In en, this message translates to:
  /// **'Asr madhab'**
  String get settingsMadhab;

  /// No description provided for @settingsAdjust.
  ///
  /// In en, this message translates to:
  /// **'Adjust times (minutes)'**
  String get settingsAdjust;

  /// No description provided for @settingsAdjustAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get settingsAdjustAuto;

  /// No description provided for @settingsAdjustCustom.
  ///
  /// In en, this message translates to:
  /// **'Adjusted'**
  String get settingsAdjustCustom;

  /// No description provided for @settingsAppSection.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get settingsAppSection;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @methodKarachi.
  ///
  /// In en, this message translates to:
  /// **'Karachi (University of Islamic Sciences)'**
  String get methodKarachi;

  /// No description provided for @methodKarachiHint.
  ///
  /// In en, this message translates to:
  /// **'Bangladesh, India, Pakistan · recommended'**
  String get methodKarachiHint;

  /// No description provided for @methodMwl.
  ///
  /// In en, this message translates to:
  /// **'Muslim World League'**
  String get methodMwl;

  /// No description provided for @methodMwlHint.
  ///
  /// In en, this message translates to:
  /// **'Europe and other regions'**
  String get methodMwlHint;

  /// No description provided for @methodUmmAlQura.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura'**
  String get methodUmmAlQura;

  /// No description provided for @methodUmmAlQuraHint.
  ///
  /// In en, this message translates to:
  /// **'Saudi Arabia'**
  String get methodUmmAlQuraHint;

  /// No description provided for @methodIsna.
  ///
  /// In en, this message translates to:
  /// **'ISNA'**
  String get methodIsna;

  /// No description provided for @methodIsnaHint.
  ///
  /// In en, this message translates to:
  /// **'North America'**
  String get methodIsnaHint;

  /// No description provided for @madhabHanafi.
  ///
  /// In en, this message translates to:
  /// **'Hanafi'**
  String get madhabHanafi;

  /// No description provided for @madhabShafi.
  ///
  /// In en, this message translates to:
  /// **'Shafi\'i and others'**
  String get madhabShafi;

  /// No description provided for @prayerSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer time calculation'**
  String get prayerSettingsTitle;

  /// No description provided for @prayerCalibrated.
  ///
  /// In en, this message translates to:
  /// **'Matched to the Islamic Foundation timetable for {district}'**
  String prayerCalibrated(String district);

  /// No description provided for @prayerAdjustTitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust by hand (minutes)'**
  String get prayerAdjustTitle;

  /// No description provided for @prayerAdjustHint.
  ///
  /// In en, this message translates to:
  /// **'Only change these if your local mosque\'s times differ.'**
  String get prayerAdjustHint;

  /// No description provided for @prayerAdjustLess.
  ///
  /// In en, this message translates to:
  /// **'{prayer} one minute earlier'**
  String prayerAdjustLess(String prayer);

  /// No description provided for @prayerAdjustMore.
  ///
  /// In en, this message translates to:
  /// **'{prayer} one minute later'**
  String prayerAdjustMore(String prayer);

  /// No description provided for @locationSaved.
  ///
  /// In en, this message translates to:
  /// **'Prayer times now follow {district}.'**
  String locationSaved(String district);

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @sourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'Sources & about'**
  String get sourcesTitle;

  /// No description provided for @sourcesQuranArabic.
  ///
  /// In en, this message translates to:
  /// **'Quran Arabic text'**
  String get sourcesQuranArabic;

  /// No description provided for @sourcesTanzil.
  ///
  /// In en, this message translates to:
  /// **'Tanzil Project · CC BY 3.0 · unchanged'**
  String get sourcesTanzil;

  /// No description provided for @sourcesBanglaTranslations.
  ///
  /// In en, this message translates to:
  /// **'Bangla translations'**
  String get sourcesBanglaTranslations;

  /// No description provided for @sourcesEnglishTranslation.
  ///
  /// In en, this message translates to:
  /// **'English translation'**
  String get sourcesEnglishTranslation;

  /// No description provided for @sourcesTranslationLine.
  ///
  /// In en, this message translates to:
  /// **'{publisher} · QuranEnc.com · version {version}'**
  String sourcesTranslationLine(String publisher, String version);

  /// No description provided for @sourcesReportErrors.
  ///
  /// In en, this message translates to:
  /// **'Found a mistake in a translation? Tell QuranEnc'**
  String get sourcesReportErrors;

  /// No description provided for @sourcesPrayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get sourcesPrayerTimes;

  /// No description provided for @sourcesPrayerTimesBody.
  ///
  /// In en, this message translates to:
  /// **'Astronomical calculation (adhan_dart, MIT), matched in Bangladesh to the Islamic Foundation\'s district timetables.'**
  String get sourcesPrayerTimesBody;

  /// No description provided for @sourcesDistricts.
  ///
  /// In en, this message translates to:
  /// **'District locations'**
  String get sourcesDistricts;

  /// No description provided for @sourcesDistrictsBody.
  ///
  /// In en, this message translates to:
  /// **'bangladesh-geocode by Nuhil Mehdy (MIT).'**
  String get sourcesDistrictsBody;

  /// No description provided for @sourcesPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get sourcesPrivacy;

  /// No description provided for @sourcesLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get sourcesLicenses;

  /// No description provided for @sourcesFooter.
  ///
  /// In en, this message translates to:
  /// **'Deen Sathi · ad-free'**
  String get sourcesFooter;

  /// No description provided for @methodKarachiShort.
  ///
  /// In en, this message translates to:
  /// **'Karachi'**
  String get methodKarachiShort;

  /// No description provided for @sourcesTanzilTitle.
  ///
  /// In en, this message translates to:
  /// **'Tanzil Quran Text (Uthmani)'**
  String get sourcesTanzilTitle;

  /// No description provided for @linkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link. Copy it instead.'**
  String get linkOpenFailed;

  /// No description provided for @trackerPrivateNote.
  ///
  /// In en, this message translates to:
  /// **'Saved only on this phone'**
  String get trackerPrivateNote;

  /// No description provided for @trackerBeforeRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan starts on {date}. From then you can keep track of your fasts, prayers, taraweeh and Quran reading here.'**
  String trackerBeforeRamadan(String date);

  /// No description provided for @trackerTodayProgress.
  ///
  /// In en, this message translates to:
  /// **'Fast {day} · today\'s progress'**
  String trackerTodayProgress(String day);

  /// No description provided for @trackerDayProgress.
  ///
  /// In en, this message translates to:
  /// **'Fast {day} · progress'**
  String trackerDayProgress(String day);

  /// No description provided for @trackerDoneCount.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} done'**
  String trackerDoneCount(String done, String total);

  /// No description provided for @trackerStreak.
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get trackerStreak;

  /// No description provided for @trackerStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'Fasting streak: {days} days'**
  String trackerStreakLabel(String days);

  /// No description provided for @trackerDayCell.
  ///
  /// In en, this message translates to:
  /// **'{weekday}, fast {day}'**
  String trackerDayCell(String weekday, String day);

  /// No description provided for @trackerFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get trackerFast;

  /// No description provided for @trackerTaraweeh.
  ///
  /// In en, this message translates to:
  /// **'Taraweeh'**
  String get trackerTaraweeh;

  /// No description provided for @trackerQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran reading'**
  String get trackerQuran;

  /// No description provided for @duasCategoryRamadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get duasCategoryRamadan;

  /// No description provided for @duasCategoryMorningEvening.
  ///
  /// In en, this message translates to:
  /// **'Morning & evening'**
  String get duasCategoryMorningEvening;

  /// No description provided for @duasCategoryPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get duasCategoryPrayer;

  /// No description provided for @duasCategoryDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get duasCategoryDaily;

  /// No description provided for @duasPronunciation.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation'**
  String get duasPronunciation;

  /// No description provided for @duasMeaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get duasMeaning;

  /// No description provided for @duasSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String duasSource(String source);

  /// No description provided for @duasCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get duasCopy;

  /// No description provided for @duasCopied.
  ///
  /// In en, this message translates to:
  /// **'Dua copied'**
  String get duasCopied;

  /// No description provided for @tasbihReset.
  ///
  /// In en, this message translates to:
  /// **'Start again from zero'**
  String get tasbihReset;

  /// No description provided for @tasbihSubhanallah.
  ///
  /// In en, this message translates to:
  /// **'Subhanallah'**
  String get tasbihSubhanallah;

  /// No description provided for @tasbihAlhamdulillah.
  ///
  /// In en, this message translates to:
  /// **'Alhamdulillah'**
  String get tasbihAlhamdulillah;

  /// No description provided for @tasbihAllahuAkbar.
  ///
  /// In en, this message translates to:
  /// **'Allahu Akbar'**
  String get tasbihAllahuAkbar;

  /// No description provided for @tasbihSubhanallahMeaning.
  ///
  /// In en, this message translates to:
  /// **'Glory be to Allah'**
  String get tasbihSubhanallahMeaning;

  /// No description provided for @tasbihAlhamdulillahMeaning.
  ///
  /// In en, this message translates to:
  /// **'All praise is for Allah'**
  String get tasbihAlhamdulillahMeaning;

  /// No description provided for @tasbihAllahuAkbarMeaning.
  ///
  /// In en, this message translates to:
  /// **'Allah is the Greatest'**
  String get tasbihAllahuAkbarMeaning;

  /// No description provided for @tasbihOfTarget.
  ///
  /// In en, this message translates to:
  /// **'/ {target}'**
  String tasbihOfTarget(String target);

  /// No description provided for @tasbihDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tasbihDone;

  /// No description provided for @tasbihTapLabel.
  ///
  /// In en, this message translates to:
  /// **'Count {dhikr}, now {count}'**
  String tasbihTapLabel(String dhikr, String count);

  /// No description provided for @tasbihHint.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere · a light vibration on each tap'**
  String get tasbihHint;

  /// No description provided for @tasbihTodayTotal.
  ///
  /// In en, this message translates to:
  /// **'Today in total'**
  String get tasbihTodayTotal;

  /// No description provided for @tasbihTimes.
  ///
  /// In en, this message translates to:
  /// **'{count} times'**
  String tasbihTimes(String count);

  /// No description provided for @qiblaFrom.
  ///
  /// In en, this message translates to:
  /// **'Qibla direction from {district}'**
  String qiblaFrom(String district);

  /// No description provided for @qiblaFacing.
  ///
  /// In en, this message translates to:
  /// **'You are facing the Qibla'**
  String get qiblaFacing;

  /// No description provided for @qiblaTurnLeft.
  ///
  /// In en, this message translates to:
  /// **'Turn left'**
  String get qiblaTurnLeft;

  /// No description provided for @qiblaTurnRight.
  ///
  /// In en, this message translates to:
  /// **'Turn right'**
  String get qiblaTurnRight;

  /// No description provided for @qiblaAngle.
  ///
  /// In en, this message translates to:
  /// **'Qibla angle'**
  String get qiblaAngle;

  /// No description provided for @qiblaDirection.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get qiblaDirection;

  /// No description provided for @qiblaDegrees.
  ///
  /// In en, this message translates to:
  /// **'{degrees}°'**
  String qiblaDegrees(String degrees);

  /// No description provided for @qiblaDistance.
  ///
  /// In en, this message translates to:
  /// **'Makkah is about {km} km away'**
  String qiblaDistance(String km);

  /// No description provided for @qiblaCompassLabel.
  ///
  /// In en, this message translates to:
  /// **'Compass: the Qibla is {degrees} degrees from north'**
  String qiblaCompassLabel(String degrees);

  /// No description provided for @qiblaCalibrateTip.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone flat. If the direction looks wrong, move the phone in a figure 8 a few times. Keep away from magnets and metal.'**
  String get qiblaCalibrateTip;

  /// No description provided for @qiblaNoCompass.
  ///
  /// In en, this message translates to:
  /// **'There is no compass here, so north is at the top of the picture. Find north with a compass or the sun, then turn {degrees}° clockwise from north to face the Qibla.'**
  String qiblaNoCompass(String degrees);

  /// No description provided for @compassN.
  ///
  /// In en, this message translates to:
  /// **'N'**
  String get compassN;

  /// No description provided for @compassE.
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get compassE;

  /// No description provided for @compassS.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get compassS;

  /// No description provided for @compassW.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get compassW;

  /// No description provided for @directionNorth.
  ///
  /// In en, this message translates to:
  /// **'North'**
  String get directionNorth;

  /// No description provided for @directionNorthEast.
  ///
  /// In en, this message translates to:
  /// **'North-east'**
  String get directionNorthEast;

  /// No description provided for @directionEast.
  ///
  /// In en, this message translates to:
  /// **'East'**
  String get directionEast;

  /// No description provided for @directionSouthEast.
  ///
  /// In en, this message translates to:
  /// **'South-east'**
  String get directionSouthEast;

  /// No description provided for @directionSouth.
  ///
  /// In en, this message translates to:
  /// **'South'**
  String get directionSouth;

  /// No description provided for @directionSouthWest.
  ///
  /// In en, this message translates to:
  /// **'South-west'**
  String get directionSouthWest;

  /// No description provided for @directionWest.
  ///
  /// In en, this message translates to:
  /// **'West'**
  String get directionWest;

  /// No description provided for @directionNorthWest.
  ///
  /// In en, this message translates to:
  /// **'North-west'**
  String get directionNorthWest;

  /// No description provided for @reminderChannelFasting.
  ///
  /// In en, this message translates to:
  /// **'Sehri & Iftar'**
  String get reminderChannelFasting;

  /// No description provided for @reminderChannelPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get reminderChannelPrayer;

  /// No description provided for @reminderSehriTitle.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes left for Sehri'**
  String reminderSehriTitle(String minutes);

  /// No description provided for @reminderSehriBody.
  ///
  /// In en, this message translates to:
  /// **'Sehri ends at {time} · {place}'**
  String reminderSehriBody(String time, String place);

  /// No description provided for @reminderIftarTitle.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes to Iftar'**
  String reminderIftarTitle(String minutes);

  /// No description provided for @reminderIftarBody.
  ///
  /// In en, this message translates to:
  /// **'Iftar at {time} · {place}'**
  String reminderIftarBody(String time, String place);

  /// No description provided for @reminderPrayerTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for {prayer}'**
  String reminderPrayerTitle(String prayer);

  /// No description provided for @reminderPrayerBody.
  ///
  /// In en, this message translates to:
  /// **'{time} · {place}'**
  String reminderPrayerBody(String time, String place);

  /// No description provided for @settingsRemindersSection.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get settingsRemindersSection;

  /// No description provided for @settingsReminderSehri.
  ///
  /// In en, this message translates to:
  /// **'Sehri reminder'**
  String get settingsReminderSehri;

  /// No description provided for @settingsReminderSehriSub.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes before it ends'**
  String settingsReminderSehriSub(String minutes);

  /// No description provided for @settingsReminderIftar.
  ///
  /// In en, this message translates to:
  /// **'Iftar reminder'**
  String get settingsReminderIftar;

  /// No description provided for @settingsReminderIftarSub.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes before Iftar'**
  String settingsReminderIftarSub(String minutes);

  /// No description provided for @settingsReminderPrayers.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get settingsReminderPrayers;

  /// No description provided for @settingsReminderPrayersSub.
  ///
  /// In en, this message translates to:
  /// **'A notification when each prayer time starts'**
  String get settingsReminderPrayersSub;

  /// No description provided for @settingsReminderDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications aren\'t allowed. Turn them on in your phone\'s settings.'**
  String get settingsReminderDenied;

  /// No description provided for @settingsExactAlarmNotice.
  ///
  /// In en, this message translates to:
  /// **'Allow \"Alarms & reminders\" so reminders come on time; otherwise they may be a few minutes late.'**
  String get settingsExactAlarmNotice;

  /// No description provided for @settingsExactAlarmAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get settingsExactAlarmAllow;

  /// No description provided for @settingsBatteryNotice.
  ///
  /// In en, this message translates to:
  /// **'On some phones, battery saving stops reminders.'**
  String get settingsBatteryNotice;

  /// No description provided for @settingsBatteryHelpLink.
  ///
  /// In en, this message translates to:
  /// **'See how to fix it'**
  String get settingsBatteryHelpLink;

  /// No description provided for @batteryHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Getting reminders reliably'**
  String get batteryHelpTitle;

  /// No description provided for @batteryHelpIntro.
  ///
  /// In en, this message translates to:
  /// **'Many phones block notifications from closed apps to save battery. Do these steps once.'**
  String get batteryHelpIntro;

  /// No description provided for @batteryHelpStepBattery.
  ///
  /// In en, this message translates to:
  /// **'Settings › Apps › Deen Sathi › Battery: choose \"Unrestricted\".'**
  String get batteryHelpStepBattery;

  /// No description provided for @batteryHelpStepXiaomi.
  ///
  /// In en, this message translates to:
  /// **'Xiaomi/Redmi/Poco: turn on \"Autostart\" in App info and set Battery saver to \"No restrictions\".'**
  String get batteryHelpStepXiaomi;

  /// No description provided for @batteryHelpStepSamsung.
  ///
  /// In en, this message translates to:
  /// **'Samsung: Settings › Battery › Background usage limits: add Deen Sathi to \"Never sleeping apps\".'**
  String get batteryHelpStepSamsung;

  /// No description provided for @batteryHelpStepOther.
  ///
  /// In en, this message translates to:
  /// **'Oppo/Vivo/Realme: turn on \"Auto launch\" and \"Allow background activity\" in App info.'**
  String get batteryHelpStepOther;

  /// No description provided for @batteryHelpStepExact.
  ///
  /// In en, this message translates to:
  /// **'Keep Deen Sathi\'s \"Alarms & reminders\" permission on.'**
  String get batteryHelpStepExact;

  /// No description provided for @batteryHelpOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Reminders are refreshed every time you open the app, so open it now and then.'**
  String get batteryHelpOpenApp;

  /// No description provided for @lastNightsTitle.
  ///
  /// In en, this message translates to:
  /// **'The last ten nights'**
  String get lastNightsTitle;

  /// No description provided for @lastNightsTonight.
  ///
  /// In en, this message translates to:
  /// **'Tonight is night {night} of Ramadan'**
  String lastNightsTonight(String night);

  /// No description provided for @lastNightsOdd.
  ///
  /// In en, this message translates to:
  /// **'Odd night'**
  String get lastNightsOdd;

  /// No description provided for @lastNightsHint.
  ///
  /// In en, this message translates to:
  /// **'Look for Laylatul Qadr in the odd nights of the last ten nights of Ramadan. (Sahih al-Bukhari 2017)'**
  String get lastNightsHint;

  /// No description provided for @lastNightsNight.
  ///
  /// In en, this message translates to:
  /// **'Night {night}'**
  String lastNightsNight(String night);

  /// No description provided for @lastNightsDua.
  ///
  /// In en, this message translates to:
  /// **'Dua for Laylatul Qadr'**
  String get lastNightsDua;

  /// No description provided for @widgetNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {prayer}'**
  String widgetNext(String prayer);

  /// No description provided for @widgetEvent.
  ///
  /// In en, this message translates to:
  /// **'{name} {time}'**
  String widgetEvent(String name, String time);

  /// No description provided for @widgetPlaceDate.
  ///
  /// In en, this message translates to:
  /// **'{place} · {day} {month}'**
  String widgetPlaceDate(String place, String day, String month);

  /// No description provided for @widgetOpenApp.
  ///
  /// In en, this message translates to:
  /// **'Open the app to update the times'**
  String get widgetOpenApp;

  /// No description provided for @announcementChannel.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get announcementChannel;

  /// No description provided for @settingsPrivacySection.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacySection;

  /// No description provided for @settingsCrashReports.
  ///
  /// In en, this message translates to:
  /// **'Send crash reports'**
  String get settingsCrashReports;

  /// No description provided for @settingsCrashReportsSub.
  ///
  /// In en, this message translates to:
  /// **'Helps us find and fix crashes. Your district, tracker and Quran reading aren\'t included.'**
  String get settingsCrashReportsSub;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @errorNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t allowed now. Check the group and try again.'**
  String get errorNotAllowed;

  /// No description provided for @groupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'30 juz, read together'**
  String get groupSubtitle;

  /// No description provided for @groupMembers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{number} members}}'**
  String groupMembers(int count, String number);

  /// No description provided for @groupDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day left} other{{number} days left}}'**
  String groupDaysLeft(int count, String number);

  /// No description provided for @groupLastDay.
  ///
  /// In en, this message translates to:
  /// **'Last day today'**
  String get groupLastDay;

  /// No description provided for @groupOverdue.
  ///
  /// In en, this message translates to:
  /// **'Time is up'**
  String get groupOverdue;

  /// No description provided for @groupCompletedPill.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get groupCompletedPill;

  /// No description provided for @groupArchivedPill.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get groupArchivedPill;

  /// No description provided for @groupPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Groups open by invitation only. Nobody can find one without its code.'**
  String get groupPrivacy;

  /// No description provided for @groupEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish the Quran together'**
  String get groupEmptyTitle;

  /// No description provided for @groupEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Share the 30 juz with family or friends. Everyone reads their part, and you see the progress together.'**
  String get groupEmptyBody;

  /// No description provided for @groupNew.
  ///
  /// In en, this message translates to:
  /// **'Create a group'**
  String get groupNew;

  /// No description provided for @groupJoinWithCode.
  ///
  /// In en, this message translates to:
  /// **'Join with a code'**
  String get groupJoinWithCode;

  /// No description provided for @groupYourName.
  ///
  /// In en, this message translates to:
  /// **'Your name in groups'**
  String get groupYourName;

  /// No description provided for @groupBlocked.
  ///
  /// In en, this message translates to:
  /// **'You can\'t create or join groups now. You can still leave the ones you are in.'**
  String get groupBlocked;

  /// No description provided for @groupGone.
  ///
  /// In en, this message translates to:
  /// **'This group is no longer available to you.'**
  String get groupGone;

  /// No description provided for @groupForget.
  ///
  /// In en, this message translates to:
  /// **'Remove from my list'**
  String get groupForget;

  /// No description provided for @groupNameSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'What should the group call you?'**
  String get groupNameSheetTitle;

  /// No description provided for @groupDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get groupDisplayName;

  /// No description provided for @groupDisplayNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Rafi'**
  String get groupDisplayNameHint;

  /// No description provided for @groupDisplayNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Only members of your groups see it.'**
  String get groupDisplayNameHelper;

  /// No description provided for @groupPhoneOnly.
  ///
  /// In en, this message translates to:
  /// **'No email or phone number needed. Your groups are tied to this phone: if you delete the app, you lose access to them.'**
  String get groupPhoneOnly;

  /// No description provided for @groupNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Write a name of up to {max} characters.'**
  String groupNameInvalid(String max);

  /// No description provided for @groupContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get groupContinue;

  /// No description provided for @groupName.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get groupName;

  /// No description provided for @groupNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Our family'**
  String get groupNameHint;

  /// No description provided for @groupSplitTitle.
  ///
  /// In en, this message translates to:
  /// **'Sharing the juz'**
  String get groupSplitTitle;

  /// No description provided for @groupSplitChoose.
  ///
  /// In en, this message translates to:
  /// **'Members choose'**
  String get groupSplitChoose;

  /// No description provided for @groupSplitChooseSub.
  ///
  /// In en, this message translates to:
  /// **'Everyone takes the juz they want'**
  String get groupSplitChooseSub;

  /// No description provided for @groupSplitEven.
  ///
  /// In en, this message translates to:
  /// **'Split evenly'**
  String get groupSplitEven;

  /// No description provided for @groupSplitEvenSub.
  ///
  /// In en, this message translates to:
  /// **'You share them out once everyone has joined'**
  String get groupSplitEvenSub;

  /// No description provided for @groupDeadlineTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish within'**
  String get groupDeadlineTitle;

  /// No description provided for @groupDeadlineTen.
  ///
  /// In en, this message translates to:
  /// **'10 days'**
  String get groupDeadlineTen;

  /// No description provided for @groupDeadlineTwenty.
  ///
  /// In en, this message translates to:
  /// **'20 days'**
  String get groupDeadlineTwenty;

  /// No description provided for @groupDeadlineRamadan.
  ///
  /// In en, this message translates to:
  /// **'Within Ramadan'**
  String get groupDeadlineRamadan;

  /// No description provided for @groupDeadlineKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep the current date'**
  String get groupDeadlineKeep;

  /// No description provided for @groupUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String groupUntil(String date);

  /// No description provided for @groupMaxMembers.
  ///
  /// In en, this message translates to:
  /// **'Most members'**
  String get groupMaxMembers;

  /// No description provided for @groupCreate.
  ///
  /// In en, this message translates to:
  /// **'Create group'**
  String get groupCreate;

  /// No description provided for @groupSettings.
  ///
  /// In en, this message translates to:
  /// **'Group settings'**
  String get groupSettings;

  /// No description provided for @groupJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a group'**
  String get groupJoinTitle;

  /// No description provided for @groupJoinBody.
  ///
  /// In en, this message translates to:
  /// **'Ask someone in the group for its invite link or code, then paste it here.'**
  String get groupJoinBody;

  /// No description provided for @groupInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get groupInviteCode;

  /// No description provided for @groupPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get groupPaste;

  /// No description provided for @groupJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get groupJoin;

  /// No description provided for @groupCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'This code doesn\'t work. It may have been replaced; ask for the newest one.'**
  String get groupCodeWrong;

  /// No description provided for @groupFullOrClosed.
  ///
  /// In en, this message translates to:
  /// **'You can\'t join: the group is full or closed.'**
  String get groupFullOrClosed;

  /// No description provided for @groupLimitReached.
  ///
  /// In en, this message translates to:
  /// **'You have reached the limit: {groups} groups, {owned} of them your own.'**
  String groupLimitReached(String groups, String owned);

  /// No description provided for @groupConflict.
  ///
  /// In en, this message translates to:
  /// **'The group has changed since. Here is the newest state.'**
  String get groupConflict;

  /// No description provided for @groupProgress.
  ///
  /// In en, this message translates to:
  /// **'Group progress'**
  String get groupProgress;

  /// No description provided for @groupJuzDone.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} juz done'**
  String groupJuzDone(String done, String total);

  /// No description provided for @groupRound.
  ///
  /// In en, this message translates to:
  /// **'Khatm {number}'**
  String groupRound(String number);

  /// No description provided for @groupLegendDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get groupLegendDone;

  /// No description provided for @groupLegendMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get groupLegendMine;

  /// No description provided for @groupLegendTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get groupLegendTaken;

  /// No description provided for @groupLegendFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get groupLegendFree;

  /// No description provided for @groupMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get groupMe;

  /// No description provided for @groupJuz.
  ///
  /// In en, this message translates to:
  /// **'Juz {number}'**
  String groupJuz(String number);

  /// No description provided for @groupJuzLabel.
  ///
  /// In en, this message translates to:
  /// **'Juz {number}, {state}'**
  String groupJuzLabel(String number, String state);

  /// No description provided for @groupJuzTakenBy.
  ///
  /// In en, this message translates to:
  /// **'{name} is reading it'**
  String groupJuzTakenBy(String name);

  /// No description provided for @groupJuzDoneBy.
  ///
  /// In en, this message translates to:
  /// **'{name} has read it'**
  String groupJuzDoneBy(String name);

  /// No description provided for @groupJuzMine.
  ///
  /// In en, this message translates to:
  /// **'It\'s yours to read'**
  String get groupJuzMine;

  /// No description provided for @groupJuzMineDone.
  ///
  /// In en, this message translates to:
  /// **'You have read it'**
  String get groupJuzMineDone;

  /// No description provided for @groupJuzFree.
  ///
  /// In en, this message translates to:
  /// **'Nobody has taken it yet'**
  String get groupJuzFree;

  /// No description provided for @groupTake.
  ///
  /// In en, this message translates to:
  /// **'I\'ll read it'**
  String get groupTake;

  /// No description provided for @groupMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get groupMarkDone;

  /// No description provided for @groupUndoDone.
  ///
  /// In en, this message translates to:
  /// **'Not read yet'**
  String get groupUndoDone;

  /// No description provided for @groupRelease.
  ///
  /// In en, this message translates to:
  /// **'Give it back'**
  String get groupRelease;

  /// No description provided for @groupReleaseOther.
  ///
  /// In en, this message translates to:
  /// **'Take it back'**
  String get groupReleaseOther;

  /// No description provided for @groupAssign.
  ///
  /// In en, this message translates to:
  /// **'Give to a member'**
  String get groupAssign;

  /// No description provided for @groupAssignTitle.
  ///
  /// In en, this message translates to:
  /// **'Who reads juz {number}?'**
  String groupAssignTitle(String number);

  /// No description provided for @groupYourJuz.
  ///
  /// In en, this message translates to:
  /// **'Your juz: {list}'**
  String groupYourJuz(String list);

  /// No description provided for @groupYourJuzSub.
  ///
  /// In en, this message translates to:
  /// **'Tell the group when you finish one'**
  String get groupYourJuzSub;

  /// No description provided for @groupFinishJuz.
  ///
  /// In en, this message translates to:
  /// **'Juz {number} read'**
  String groupFinishJuz(String number);

  /// No description provided for @groupPickHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a free juz to take it'**
  String get groupPickHint;

  /// No description provided for @groupMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get groupMembersTitle;

  /// No description provided for @groupMemberStats.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} juz read'**
  String groupMemberStats(String done, String total);

  /// No description provided for @groupMemberNoJuz.
  ///
  /// In en, this message translates to:
  /// **'No juz yet'**
  String get groupMemberNoJuz;

  /// No description provided for @groupOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get groupOwner;

  /// No description provided for @groupInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get groupInvite;

  /// No description provided for @groupInviteBody.
  ///
  /// In en, this message translates to:
  /// **'Send the link to the people you want in the group. They can also type in the code. Anyone who has either can join.'**
  String get groupInviteBody;

  /// No description provided for @groupCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get groupCopyCode;

  /// No description provided for @groupCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get groupCodeCopied;

  /// No description provided for @groupNewCode.
  ///
  /// In en, this message translates to:
  /// **'Make a new code'**
  String get groupNewCode;

  /// No description provided for @groupNewCodeBody.
  ///
  /// In en, this message translates to:
  /// **'The old code stops working. Members stay in the group.'**
  String get groupNewCodeBody;

  /// No description provided for @groupNewCodeDone.
  ///
  /// In en, this message translates to:
  /// **'New code ready'**
  String get groupNewCodeDone;

  /// No description provided for @groupMore.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get groupMore;

  /// No description provided for @groupSplitNow.
  ///
  /// In en, this message translates to:
  /// **'Split evenly now'**
  String get groupSplitNow;

  /// No description provided for @groupSplitNowBody.
  ///
  /// In en, this message translates to:
  /// **'The juz not read yet are shared out again among {number} members.'**
  String groupSplitNowBody(String number);

  /// No description provided for @groupSplitCard.
  ///
  /// In en, this message translates to:
  /// **'Has everyone joined? Share out the juz.'**
  String get groupSplitCard;

  /// No description provided for @groupLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave group'**
  String get groupLeave;

  /// No description provided for @groupLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Your unread juz become free. What you have read stays.'**
  String get groupLeaveBody;

  /// No description provided for @groupLeaveOwnerBody.
  ///
  /// In en, this message translates to:
  /// **'Your unread juz become free, and {name} becomes the owner.'**
  String groupLeaveOwnerBody(String name);

  /// No description provided for @groupLeaveLastBody.
  ///
  /// In en, this message translates to:
  /// **'You are the only member, so the group will be deleted.'**
  String get groupLeaveLastBody;

  /// No description provided for @groupDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete group'**
  String get groupDelete;

  /// No description provided for @groupDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The group and its progress are deleted for everyone. This can\'t be undone.'**
  String get groupDeleteBody;

  /// No description provided for @groupHandOver.
  ///
  /// In en, this message translates to:
  /// **'Make owner'**
  String get groupHandOver;

  /// No description provided for @groupHandOverBody.
  ///
  /// In en, this message translates to:
  /// **'{name} becomes the owner, and you stay as a member.'**
  String groupHandOverBody(String name);

  /// No description provided for @groupRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from group'**
  String get groupRemove;

  /// No description provided for @groupRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s unread juz become free. The invite code changes too, so codes you already sent stop working.'**
  String groupRemoveBody(String name);

  /// No description provided for @groupCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Alhamdulillah, the khatm is complete'**
  String get groupCompleteTitle;

  /// No description provided for @groupCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'All 30 juz have been read.'**
  String get groupCompleteBody;

  /// No description provided for @groupNextRound.
  ///
  /// In en, this message translates to:
  /// **'Start another khatm'**
  String get groupNextRound;

  /// No description provided for @groupArchivedNotice.
  ///
  /// In en, this message translates to:
  /// **'This group is archived. You can look, but not change anything.'**
  String get groupArchivedNotice;

  /// No description provided for @moreFooterOnline.
  ///
  /// In en, this message translates to:
  /// **'Ad-free · only Group Khatm goes online'**
  String get moreFooterOnline;

  /// No description provided for @copyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t copy. Press and hold the text to copy it.'**
  String get copyFailed;

  /// No description provided for @pasteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t paste. Press and hold the box to paste.'**
  String get pasteFailed;

  /// No description provided for @groupReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get groupReport;

  /// No description provided for @groupReportGroup.
  ///
  /// In en, this message translates to:
  /// **'Report group'**
  String get groupReportGroup;

  /// No description provided for @groupReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report {name}'**
  String groupReportTitle(String name);

  /// No description provided for @groupReportBody.
  ///
  /// In en, this message translates to:
  /// **'What is wrong? The Deen Sathi team sees your report. The group isn\'t told who sent it.'**
  String get groupReportBody;

  /// No description provided for @groupReportName.
  ///
  /// In en, this message translates to:
  /// **'Offensive name'**
  String get groupReportName;

  /// No description provided for @groupReportBehaviour.
  ///
  /// In en, this message translates to:
  /// **'Bad behaviour'**
  String get groupReportBehaviour;

  /// No description provided for @groupReportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or advertising'**
  String get groupReportSpam;

  /// No description provided for @groupReportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get groupReportOther;

  /// No description provided for @groupReportSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get groupReportSend;

  /// No description provided for @groupReportDone.
  ///
  /// In en, this message translates to:
  /// **'Report sent. Thank you.'**
  String get groupReportDone;

  /// No description provided for @groupReportRefused.
  ///
  /// In en, this message translates to:
  /// **'The report wasn\'t sent. You may have reported this before; one report is enough.'**
  String get groupReportRefused;

  /// No description provided for @groupHiddenMember.
  ///
  /// In en, this message translates to:
  /// **'Hidden member'**
  String get groupHiddenMember;

  /// No description provided for @groupHide.
  ///
  /// In en, this message translates to:
  /// **'Hide name'**
  String get groupHide;

  /// No description provided for @groupHideDone.
  ///
  /// In en, this message translates to:
  /// **'Name hidden, only on your phone.'**
  String get groupHideDone;

  /// No description provided for @groupShow.
  ///
  /// In en, this message translates to:
  /// **'Show name'**
  String get groupShow;

  /// No description provided for @groupCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy invite link'**
  String get groupCopyLink;

  /// No description provided for @groupLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get groupLinkCopied;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @accountNone.
  ///
  /// In en, this message translates to:
  /// **'You have no online account. Prayer times, the Quran and the tracker don\'t need one. One is made only when you use an online feature such as Group Khatm.'**
  String get accountNone;

  /// No description provided for @accountGroups.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{In no group} =1{In {shown} group} other{In {shown} groups}}'**
  String accountGroups(int count, String shown);

  /// No description provided for @accountAbout.
  ///
  /// In en, this message translates to:
  /// **'This account is only for Group Khatm and belongs to this phone. It holds the name you chose and the groups you are in.'**
  String get accountAbout;

  /// No description provided for @accountDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDelete;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'You leave all your groups and your name is deleted. Groups you run pass to the longest-standing member; if you are the only member, the group is deleted. Juz you have finished still count for the group, without your name. If tracker sync is on, the online copy is deleted too. This can\'t be undone.\n\nThe tracker, bookmarks and settings on this phone stay.'**
  String get accountDeleteBody;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get accountDeleted;

  /// No description provided for @accountDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Not everything was deleted. Check your internet and try again.'**
  String get accountDeleteFailed;

  /// No description provided for @accountDeleteBlocked.
  ///
  /// In en, this message translates to:
  /// **'You are out of all groups. Your account was blocked, so write to us to delete the rest; the address is in the privacy policy.'**
  String get accountDeleteBlocked;

  /// No description provided for @accountAboutGoogle.
  ///
  /// In en, this message translates to:
  /// **'This account holds your Google email, your Group Khatm name and groups and, if sync is on, your tracker. Nobody in your groups can see the email.'**
  String get accountAboutGoogle;

  /// No description provided for @accountGoogleTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get accountGoogleTitle;

  /// No description provided for @accountGoogleBody.
  ///
  /// In en, this message translates to:
  /// **'Keep your groups when you change phones and, if you like, keep the tracker the same on more than one phone.'**
  String get accountGoogleBody;

  /// No description provided for @accountGoogleButton.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get accountGoogleButton;

  /// No description provided for @accountGoogleSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Google account'**
  String get accountGoogleSignedIn;

  /// No description provided for @accountGoogleFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in didn\'t work. Check your internet and try again.'**
  String get accountGoogleFailed;

  /// No description provided for @accountGoogleConflict.
  ///
  /// In en, this message translates to:
  /// **'This Google account is already used on another phone. Leave the groups on this phone first, then sign in and join them again.'**
  String get accountGoogleConflict;

  /// No description provided for @accountSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get accountSignOut;

  /// No description provided for @accountSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get accountSignOutTitle;

  /// No description provided for @accountSignOutBody.
  ///
  /// In en, this message translates to:
  /// **'This phone no longer shows your groups or syncs the tracker. What is online stays, and comes back when you sign in again. The tracker on this phone stays.'**
  String get accountSignOutBody;

  /// No description provided for @accountSignOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-out didn\'t work. Try again.'**
  String get accountSignOutFailed;

  /// No description provided for @trackerSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'Tracker sync'**
  String get trackerSyncTitle;

  /// No description provided for @trackerSyncOff.
  ///
  /// In en, this message translates to:
  /// **'Off · saved only on this phone'**
  String get trackerSyncOff;

  /// No description provided for @trackerSyncOn.
  ///
  /// In en, this message translates to:
  /// **'Everything is synced'**
  String get trackerSyncOn;

  /// No description provided for @trackerSyncBusy.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get trackerSyncBusy;

  /// No description provided for @trackerSyncWaiting.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet; tries again when there is internet'**
  String get trackerSyncWaiting;

  /// No description provided for @trackerSyncPaused.
  ///
  /// In en, this message translates to:
  /// **'Sync is unavailable now; ticks are kept on this phone'**
  String get trackerSyncPaused;

  /// No description provided for @trackerSyncStartTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch on tracker sync?'**
  String get trackerSyncStartTitle;

  /// No description provided for @trackerSyncStartBody.
  ///
  /// In en, this message translates to:
  /// **'The ticks on this phone (fast, prayers, taraweeh, Quran) are saved online in your account. They also appear on any phone where you sign in and switch sync on. No other user of the app can see them.\n\nYou can switch it off at any time; the online copy is then deleted.'**
  String get trackerSyncStartBody;

  /// No description provided for @trackerSyncStart.
  ///
  /// In en, this message translates to:
  /// **'Switch on'**
  String get trackerSyncStart;

  /// No description provided for @trackerSyncStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch off tracker sync?'**
  String get trackerSyncStopTitle;

  /// No description provided for @trackerSyncStopBody.
  ///
  /// In en, this message translates to:
  /// **'Sync stops on all your phones and the online copy is deleted. The ticks on the phones stay.'**
  String get trackerSyncStopBody;

  /// No description provided for @trackerSyncStop.
  ///
  /// In en, this message translates to:
  /// **'Switch off'**
  String get trackerSyncStop;

  /// No description provided for @trackerSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work. Check your internet and try again.'**
  String get trackerSyncFailed;

  /// No description provided for @trackerSyncedNote.
  ///
  /// In en, this message translates to:
  /// **'Synced with your account'**
  String get trackerSyncedNote;

  /// No description provided for @moreFooterSync.
  ///
  /// In en, this message translates to:
  /// **'Ad-free · nothing personal goes online unless you choose it'**
  String get moreFooterSync;

  /// No description provided for @announcementClose.
  ///
  /// In en, this message translates to:
  /// **'Hide this message'**
  String get announcementClose;

  /// No description provided for @androidAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Get the Android app'**
  String get androidAppTitle;

  /// No description provided for @androidAppBody.
  ///
  /// In en, this message translates to:
  /// **'Only the app has Sehri, Iftar and prayer reminders.'**
  String get androidAppBody;

  /// No description provided for @homeScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to your home screen'**
  String get homeScreenTitle;

  /// No description provided for @homeScreenBody.
  ///
  /// In en, this message translates to:
  /// **'Opens like an app and keeps your records safe.'**
  String get homeScreenBody;

  /// No description provided for @installGuideIntro.
  ///
  /// In en, this message translates to:
  /// **'To use Deen Sathi like an app on an iPhone or iPad, do this once.'**
  String get installGuideIntro;

  /// No description provided for @installGuideShare.
  ///
  /// In en, this message translates to:
  /// **'Tap the browser\'s Share button (a square with an arrow pointing up). If you don\'t see it, open the ••• menu first.'**
  String get installGuideShare;

  /// No description provided for @installGuideAdd.
  ///
  /// In en, this message translates to:
  /// **'Scroll down and choose \"Add to Home Screen\".'**
  String get installGuideAdd;

  /// No description provided for @installGuideConfirm.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Add\".'**
  String get installGuideConfirm;

  /// No description provided for @installGuideOpen.
  ///
  /// In en, this message translates to:
  /// **'From now on, open it with the new icon on your home screen.'**
  String get installGuideOpen;

  /// No description provided for @installGuideNote.
  ///
  /// In en, this message translates to:
  /// **'The first time you open the new icon, choose your language and district again. Ticks and bookmarks made in the browser don\'t move there, so it\'s best to add it early. The web version has no reminders.'**
  String get installGuideNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
