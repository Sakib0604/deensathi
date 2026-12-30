import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/location/geo_point.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/core/platform/compass/compass_service.dart';
import 'package:deensathi/features/qibla/domain/qibla.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The Qibla from the chosen district.
final qiblaProvider = Provider<({District district, Qibla qibla})?>((ref) {
  final district = ref.watch(selectedDistrictProvider);
  if (district == null) return null;
  return (
    district: district,
    qibla: Qibla.from(GeoPoint(district.latitude, district.longitude)),
  );
});

/// Live heading, or null when there is no compass.
final headingProvider = StreamProvider.autoDispose<double?>(
  (ref) => ref.watch(compassServiceProvider).headings(),
);
