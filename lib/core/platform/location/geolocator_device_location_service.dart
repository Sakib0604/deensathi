import 'dart:async';

import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/location/geo_point.dart';
import 'package:deensathi/core/platform/location/device_location_service.dart';
import 'package:geolocator/geolocator.dart';

class GeolocatorDeviceLocationService implements DeviceLocationService {
  const GeolocatorDeviceLocationService();

  /// Low accuracy is enough to find a district and is quicker and kinder to
  /// the battery; it also matches the coarse-only Android permission.
  static const LocationSettings _settings = LocationSettings(
    accuracy: LocationAccuracy.low,
    timeLimit: Duration(seconds: 20),
  );

  @override
  Future<Result<GeoPoint>> currentPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const Err(AppFailure(FailureType.locationServiceDisabled));
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return Err(
          AppFailure(
            FailureType.locationPermissionDenied,
            message: permission.name,
          ),
        );
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: _settings,
      );
      return Ok(GeoPoint(position.latitude, position.longitude));
    } on TimeoutException {
      return const Err(AppFailure(FailureType.timeout));
    } on PermissionDeniedException catch (e) {
      return Err(
        AppFailure(FailureType.locationPermissionDenied, message: '$e'),
      );
    } on LocationServiceDisabledException {
      return const Err(AppFailure(FailureType.locationServiceDisabled));
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Location: $e'));
    }
  }
}
