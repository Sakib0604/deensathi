import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/location/geo_point.dart';
import 'package:deensathi/core/platform/location/geolocator_device_location_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Platform interface for the device's position. The rest of the app uses
/// this, never the plugin, so tests can fake it.
abstract interface class DeviceLocationService {
  /// Asks for permission if needed, then a coarse position. Fails with
  /// `locationPermissionDenied`, `locationServiceDisabled`, `timeout` or
  /// `unknown`.
  Future<Result<GeoPoint>> currentPosition();
}

/// geolocator covers Android, iOS and web, so no conditional import is
/// needed here (unlike notifications).
final deviceLocationServiceProvider = Provider<DeviceLocationService>(
  (ref) => const GeolocatorDeviceLocationService(),
);
