import 'dart:io';

import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/location/asset_district_repository.dart';
import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/location/geo_point.dart';
import 'package:deensathi/core/platform/location/device_location_service.dart';
import 'package:deensathi/core/platform/notification/notification_service.dart';
import 'package:deensathi/core/settings/app_settings.dart';
import 'package:deensathi/core/settings/settings_repository.dart';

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
