import 'dart:io';

import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/location/asset_district_repository.dart';
import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/location/geo_point.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/core/platform/links/link_opener.dart';
import 'package:deensathi/core/platform/location/device_location_service.dart';
import 'package:deensathi/core/platform/notification/notification_service.dart';
import 'package:deensathi/core/settings/app_settings.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/core/settings/settings_repository.dart';
import 'package:deensathi/core/utils/clock_provider.dart';
import 'package:deensathi/features/khatm/data/khatm_providers.dart';
import 'package:deensathi/features/khatm/domain/repositories/khatm_repository.dart';
import 'package:deensathi/features/prayer_times/data/prayer_times_providers.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_user_settings.dart';
import 'package:deensathi/features/prayer_times/domain/repositories/prayer_user_settings_repository.dart';
import 'package:deensathi/features/quran/data/quran_providers.dart';
import 'package:deensathi/features/quran/data/repositories/asset_quran_repository.dart';
import 'package:deensathi/features/quran/domain/entities/quran_prefs.dart';
import 'package:deensathi/features/quran/domain/repositories/quran_repository.dart';
import 'package:deensathi/features/tasbih/data/tasbih_providers.dart';
import 'package:deensathi/features/tasbih/domain/entities/tasbih_state.dart';
import 'package:deensathi/features/tasbih/domain/repositories/tasbih_repository.dart';
import 'package:deensathi/features/tracker/data/tracker_providers.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_log.dart';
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
  FakeNotificationService({this.isSupported = true, this.grants = true});

  @override
  final bool isSupported;
  final bool grants;
  int permissionRequests = 0;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return grants;
  }

  @override
  Future<void> scheduleReminder({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> cancelAll() async {}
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
}) async {
  final districts = await loadBundledDistricts();
  return [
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
    settingsRepositoryProvider.overrideWithValue(
      InMemorySettingsRepository(
        AppSettings(
          languageCode: language,
          districtId: districtId,
          hasOnboarded: true,
        ),
      ),
    ),
  ];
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
