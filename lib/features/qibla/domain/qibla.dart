import 'dart:math' as math;

import 'package:deensathi/core/location/district.dart' as geo;
import 'package:deensathi/core/location/geo_point.dart';

/// Eight compass points, clockwise from north.
enum CompassPoint {
  north,
  northEast,
  east,
  southEast,
  south,
  southWest,
  west,
  northWest;

  /// The nearest point to [bearing] (degrees from true north).
  static CompassPoint of(double bearing) =>
      values[((normalize(bearing) + 22.5) ~/ 45) % values.length];
}

/// 0 ≤ degrees < 360.
double normalize(double degrees) => (degrees % 360 + 360) % 360;

/// Direction and distance to the Kaaba from one place.
class Qibla {
  const Qibla({required this.bearing, required this.distanceKm});

  /// Great-circle initial bearing from [from] to the Kaaba.
  factory Qibla.from(GeoPoint from) {
    double rad(double deg) => deg * math.pi / 180;
    final lat1 = rad(from.latitude);
    final lat2 = rad(kaaba.latitude);
    final dLon = rad(kaaba.longitude - from.longitude);
    final y = math.sin(dLon);
    final x = math.cos(lat1) * math.tan(lat2) - math.sin(lat1) * math.cos(dLon);
    return Qibla(
      bearing: normalize(math.atan2(y, x) * 180 / math.pi),
      distanceKm: geo.distanceKm(from, kaaba),
    );
  }

  static const GeoPoint kaaba = GeoPoint(21.422487, 39.826206);

  /// Within this many degrees of the Qibla counts as facing it.
  static const double facingTolerance = 5;

  /// Degrees from true north, clockwise.
  final double bearing;
  final double distanceKm;

  CompassPoint get point => CompassPoint.of(bearing);

  /// Where the Qibla is relative to a phone pointing at [heading]
  /// (−180 < result ≤ 180; positive = to the right).
  double relativeTo(double heading) {
    final d = normalize(bearing - heading);
    return d > 180 ? d - 360 : d;
  }

  bool isFacing(double heading) => relativeTo(heading).abs() <= facingTolerance;
}
