import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:deensathi/app/config/app_config.dart';
import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/constants/app_urls.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/location/asset_district_repository.dart';
import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/location/geo_point.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/core/platform/crash/crash_reporter.dart';
import 'package:deensathi/core/platform/home_widget/home_widget_service.dart';
import 'package:deensathi/core/platform/install/install_platform.dart';
import 'package:deensathi/core/platform/links/link_opener.dart';
import 'package:deensathi/core/platform/location/device_location_service.dart';
import 'package:deensathi/core/platform/notification/notification_service.dart';
import 'package:deensathi/core/platform/push/push_service.dart';
import 'package:deensathi/core/settings/app_settings.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/core/settings/settings_repository.dart';
import 'package:deensathi/core/utils/clock_provider.dart';
import 'package:deensathi/features/banners/data/banner_providers.dart';
import 'package:deensathi/features/banners/domain/entities/banner_rules.dart';
import 'package:deensathi/features/banners/domain/repositories/banner_repository.dart';
import 'package:deensathi/features/group_khatm/data/group_khatm_providers.dart';
import 'package:deensathi/features/group_khatm/domain/repositories/hidden_members_repository.dart';
import 'package:deensathi/features/khatm/data/khatm_providers.dart';
import 'package:deensathi/features/khatm/domain/repositories/khatm_repository.dart';
import 'package:deensathi/features/prayer_times/data/prayer_times_providers.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_user_settings.dart';
import 'package:deensathi/features/prayer_times/domain/entities/reminder_plan.dart';
import 'package:deensathi/features/prayer_times/domain/repositories/prayer_user_settings_repository.dart';
import 'package:deensathi/features/prayer_times/domain/repositories/reminder_settings_repository.dart';
import 'package:deensathi/features/quran/data/quran_providers.dart';
import 'package:deensathi/features/quran/data/repositories/asset_quran_repository.dart';
import 'package:deensathi/features/quran/domain/entities/quran_prefs.dart';
import 'package:deensathi/features/quran/domain/repositories/quran_repository.dart';
import 'package:deensathi/features/tasbih/data/tasbih_providers.dart';
import 'package:deensathi/features/tasbih/domain/entities/tasbih_state.dart';
import 'package:deensathi/features/tasbih/domain/repositories/tasbih_repository.dart';
import 'package:deensathi/features/tracker/data/tracker_providers.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_log.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_sync.dart';
import 'package:deensathi/features/tracker/domain/repositories/tracker_repository.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

/// The real bundled district file, read from disk.
Future<List<District>> loadBundledDistricts() async {
  final result = await AssetDistrictRepository(
    loadJson: () => File(AssetDistrictRepository.assetPath).readAsString(),
  ).allDistricts();
  return result.getOrThrow();
}

class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository([this.saved = const AppSettings()]);

  AppSettings saved;
  int saveCount = 0;

  @override
  Result<AppSettings> read() => Ok(saved);

  @override
  Future<Result<void>> save(AppSettings settings) async {
    saved = settings;
    saveCount++;
    return const Ok(null);
  }
}

class FakeNotificationService implements NotificationService {
  FakeNotificationService({
    this.isSupported = true,
    this.grants = true,
    this.exact = true,
    this.maxPending = 60,
    this.needsBatteryHelp = true,
  });

  @override
  final bool isSupported;
  final bool grants;
  bool exact;
  @override
  final int maxPending;
  @override
  final bool needsBatteryHelp;
  int permissionRequests = 0;
  int exactRequests = 0;

  /// What is "on the device" after the last [replaceAll].
  List<ScheduledReminder> scheduled = const [];
  int replaceCalls = 0;
  ReminderChannelNames? channels;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return grants;
  }

  @override
  Future<bool> canScheduleExact() async => exact;

  @override
  Future<bool> requestExactAlarms() async {
    exactRequests++;
    exact = true;
    return true;
  }

  @override
  Future<void> replaceAll(
    List<ScheduledReminder> reminders, {
    required ReminderChannelNames channels,
  }) async {
    replaceCalls++;
    scheduled = reminders;
    this.channels = channels;
  }

  @override
  Future<void> cancelAll() async => scheduled = const [];

  /// Channel names given to [prepareAnnouncements], in order.
  final List<String> announcementChannels = [];
  final List<({int id, String title, String body, String? route})> shown = [];
  final StreamController<String> taps = StreamController<String>.broadcast();
  String? launchRoute;

  @override
  Future<void> prepareAnnouncements({required String channelName}) async =>
      announcementChannels.add(channelName);

  @override
  Future<void> showAnnouncement({
    required int id,
    required String title,
    required String body,
    required String channelName,
    String? route,
  }) async => shown.add((id: id, title: title, body: body, route: route));

  @override
  Stream<String> get announcementTaps => taps.stream;

  @override
  Future<String?> launchAnnouncement() async => launchRoute;
}

class FakePushService implements PushService {
  FakePushService({this.isSupported = true, this.launch});

  @override
  final bool isSupported;
  final PushMessage? launch;

  /// Everything asked of the service, in order: `start`, `+bd`, `-lang-en`.
  final List<String> calls = [];
  final Set<String> topics = {};

  /// Subscriptions wait for this when set; [failing] makes them throw.
  Completer<void>? gate;
  bool failing = false;
  final StreamController<PushMessage> receivedController =
      StreamController<PushMessage>.broadcast();
  final StreamController<PushMessage> openedController =
      StreamController<PushMessage>.broadcast();

  @override
  Future<void> start() async => calls.add('start');

  @override
  Future<void> subscribe(String topic) async {
    calls.add('+$topic');
    await gate?.future;
    if (failing) throw Exception('offline');
    topics.add(topic);
  }

  @override
  Future<void> unsubscribe(String topic) async {
    calls.add('-$topic');
    topics.remove(topic);
  }

  @override
  Stream<PushMessage> get received => receivedController.stream;

  @override
  Stream<PushMessage> get opened => openedController.stream;

  @override
  Future<PushMessage?> launchMessage() async => launch;
}

class FakeCrashReporter implements CrashReporter {
  FakeCrashReporter({this.isSupported = true});

  @override
  final bool isSupported;
  final List<bool> enabled = [];
  final List<({Object error, bool fatal})> records = [];

  @override
  Future<void> setEnabled({required bool enabled}) async =>
      this.enabled.add(enabled);

  @override
  Future<void> record(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
  }) async => records.add((error: error, fatal: fatal));
}

class FakeHomeWidgetService implements HomeWidgetService {
  FakeHomeWidgetService({this.isSupported = true});

  @override
  final bool isSupported;
  final List<String> updates = [];

  /// The last payload sent to the widgets, decoded.
  Map<String, dynamic>? get last =>
      updates.isEmpty ? null : jsonDecode(updates.last) as Map<String, dynamic>;

  @override
  Future<void> update(String payload) async => updates.add(payload);
}

class FakeDeviceLocationService implements DeviceLocationService {
  FakeDeviceLocationService(this.result);

  Result<GeoPoint> result;
  int calls = 0;

  @override
  Future<Result<GeoPoint>> currentPosition() async {
    calls++;
    return result;
  }
}

/// Overrides for a fixed moment and district, using the real calculator.
Future<List<Override>> fixedDayOverrides(
  DateTime now, {
  String districtId = 'dhaka',
  String language = 'bn',
  KhatmRepository? khatm,
  PrayerUserSettingsRepository? prayer,
  TrackerRepository? tracker,
  TasbihRepository? tasbih,
  ReminderSettingsRepository? reminders,
  NotificationService? notifications,
  HomeWidgetService homeWidget = const NoHomeWidgetService(),
  PushService push = const NoPushService(),
  CrashReporter crash = const NoCrashReporter(),
  bool remindersEnabled = false,
  bool hasOnboarded = true,
  BannerRepository? banners,
  InstallPlatform installPlatform = InstallPlatform.app,
}) async {
  final districts = await loadBundledDistricts();
  return [
    appConfigProvider.overrideWithValue(
      const AppConfig(
        flavor: AppFlavor.staging,
        apiBaseUrl: AppUrls.stagingApiBase,
        webBaseUrl: AppUrls.stagingWebBase,
      ),
    ),
    hiddenMembersRepositoryProvider.overrideWithValue(
      InMemoryHiddenMembersRepository(),
    ),
    bannerRepositoryProvider.overrideWithValue(
      banners ?? InMemoryBannerRepository(),
    ),
    installPlatformProvider.overrideWithValue(installPlatform),
    clockProvider.overrideWith((ref) => Stream.value(now)),
    todayProvider.overrideWithValue(DateTime(now.year, now.month, now.day)),
    districtsProvider.overrideWithValue(districts),
    prayerUserSettingsRepositoryProvider.overrideWithValue(
      prayer ?? InMemoryPrayerUserSettingsRepository(),
    ),
    khatmRepositoryProvider.overrideWithValue(
      khatm ?? InMemoryKhatmRepository(),
    ),
    trackerRepositoryProvider.overrideWithValue(
      tracker ?? InMemoryTrackerRepository(),
    ),
    tasbihRepositoryProvider.overrideWithValue(
      tasbih ?? InMemoryTasbihRepository(),
    ),
    reminderSettingsRepositoryProvider.overrideWithValue(
      reminders ?? InMemoryReminderSettingsRepository(),
    ),
    notificationServiceProvider.overrideWithValue(
      notifications ?? FakeNotificationService(isSupported: false),
    ),
    homeWidgetServiceProvider.overrideWithValue(homeWidget),
    pushServiceProvider.overrideWithValue(push),
    crashReporterProvider.overrideWithValue(crash),
    settingsRepositoryProvider.overrideWithValue(
      InMemorySettingsRepository(
        AppSettings(
          languageCode: language,
          districtId: districtId,
          hasOnboarded: hasOnboarded,
          remindersEnabled: remindersEnabled,
        ),
      ),
    ),
  ];
}

class InMemoryReminderSettingsRepository implements ReminderSettingsRepository {
  InMemoryReminderSettingsRepository([
    this.settings = const ReminderSettings(),
  ]);

  ReminderSettings settings;

  @override
  Result<ReminderSettings> read() => Ok(settings);

  @override
  Future<Result<void>> save(ReminderSettings next) async {
    settings = next;
    return const Ok(null);
  }
}

class InMemoryHiddenMembersRepository implements HiddenMembersRepository {
  Set<String> uids = {};

  @override
  Result<Set<String>> read() => Ok(uids);

  @override
  Future<Result<void>> save(Set<String> next) async {
    uids = next;
    return const Ok(null);
  }
}

class InMemoryTasbihRepository implements TasbihRepository {
  InMemoryTasbihRepository([this.state]);

  TasbihState? state;

  @override
  Result<TasbihState?> read() => Ok(state);

  @override
  Future<Result<void>> save(TasbihState next) async {
    state = next;
    return const Ok(null);
  }
}

class InMemoryTrackerRepository implements TrackerRepository {
  InMemoryTrackerRepository([this.log = const TrackerLog()]);

  TrackerLog log;

  @override
  Result<TrackerLog> readLog() => Ok(log);

  @override
  Future<Result<void>> saveLog(TrackerLog next) async {
    log = next;
    return const Ok(null);
  }

  TrackerSync sync = const TrackerSync();

  @override
  Result<TrackerSync> readSync() => Ok(sync);

  @override
  Future<Result<void>> saveSync(TrackerSync next) async {
    sync = next;
    return const Ok(null);
  }
}

class InMemoryKhatmRepository implements KhatmRepository {
  InMemoryKhatmRepository([Map<DateTime, int>? log]) : log = {...?log};

  Map<DateTime, int> log;

  @override
  Result<Map<DateTime, int>> readLog() => Ok(log);

  @override
  Future<Result<void>> saveLog(Map<DateTime, int> next) async {
    log = {...next};
    return const Ok(null);
  }
}

class InMemoryQuranPrefsRepository implements QuranPrefsRepository {
  InMemoryQuranPrefsRepository([this.saved = const QuranPrefs()]);

  QuranPrefs saved;

  @override
  Result<QuranPrefs> read() => Ok(saved);

  @override
  Future<Result<void>> save(QuranPrefs prefs) async {
    saved = prefs;
    return const Ok(null);
  }
}

/// The real bundled Quran files, read from disk.
AssetQuranRepository diskQuranRepository() => AssetQuranRepository(
  loadString: (path) async => File(path).readAsStringSync(),
);

/// Overrides for Quran screens: real data, in-memory reading prefs.
List<Override> quranOverrides(InMemoryQuranPrefsRepository prefs) => [
  quranRepositoryProvider.overrideWithValue(diskQuranRepository()),
  quranPrefsRepositoryProvider.overrideWithValue(prefs),
];

class InMemoryPrayerUserSettingsRepository
    implements PrayerUserSettingsRepository {
  InMemoryPrayerUserSettingsRepository([
    this.saved = const PrayerUserSettings(),
  ]);

  PrayerUserSettings saved;

  @override
  Result<PrayerUserSettings> read() => Ok(saved);

  @override
  Future<Result<void>> save(PrayerUserSettings settings) async {
    saved = settings;
    return const Ok(null);
  }
}

class FakeLinkOpener implements LinkOpener {
  FakeLinkOpener({this.succeeds = true});

  final bool succeeds;
  final List<String> opened = [];

  @override
  Future<bool> open(String url) async {
    opened.add(url);
    return succeeds;
  }
}

class InMemoryBannerRepository implements BannerRepository {
  InMemoryBannerRepository([this.dismissals = const BannerDismissals()]);

  BannerDismissals dismissals;

  @override
  Result<BannerDismissals> read() => Ok(dismissals);

  @override
  Future<Result<void>> save(BannerDismissals next) async {
    dismissals = next;
    return const Ok(null);
  }
}
