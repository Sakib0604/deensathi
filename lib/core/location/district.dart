import 'dart:math' as math;

import 'package:deensathi/core/location/geo_point.dart';

/// One of Bangladesh's 64 districts. [id] is a stable slug (`dhaka`,
/// `coxs-bazar`) used as the key for Remote Config offsets and FCM topics.
class District {
  const District({
    required this.id,
    required this.nameEn,
    required this.nameBn,
    required this.division,
    required this.latitude,
    required this.longitude,
  });

  final String id;
  final String nameEn;
  final String nameBn;
  final String division;
  final double latitude;
  final double longitude;

  String name({required bool bangla}) => bangla ? nameBn : nameEn;

  /// Search match on either name, ignoring case and surrounding spaces.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return nameBn.contains(q) || nameEn.toLowerCase().contains(q);
  }
}

/// Domain rules over the district list.
extension DistrictList on List<District> {
  District? byId(String? id) {
    if (id == null) return null;
    for (final d in this) {
      if (d.id == id) return d;
    }
    return null;
  }

  /// Farther than this from every district headquarters means the point is
  /// outside Bangladesh (the widest gap from any spot in the country to its
  /// district HQ is well under this).
  static const double maxDistrictDistanceKm = 100;

  /// The district whose headquarters is closest to [point], or null when the
  /// point is outside Bangladesh or the list is empty.
  District? nearestTo(GeoPoint point) {
    District? best;
    var bestKm = double.infinity;
    for (final d in this) {
      final km = distanceKm(point, GeoPoint(d.latitude, d.longitude));
      if (km < bestKm) {
        best = d;
        bestKm = km;
      }
    }
    return bestKm <= maxDistrictDistanceKm ? best : null;
  }

  /// Filtered by [query] and sorted by the name in the current language.
  List<District> search(String query, {required bool bangla}) {
    return where((d) => d.matches(query)).toList()..sort(
      (a, b) => a.name(bangla: bangla).compareTo(b.name(bangla: bangla)),
    );
  }
}

/// Great-circle distance in kilometres (haversine).
double distanceKm(GeoPoint a, GeoPoint b) {
  const earthRadiusKm = 6371.0;
  double rad(double deg) => deg * math.pi / 180;
  final dLat = rad(b.latitude - a.latitude);
  final dLon = rad(b.longitude - a.longitude);
  final h =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(a.latitude)) *
          math.cos(rad(b.latitude)) *
          math.pow(math.sin(dLon / 2), 2);
  return 2 * earthRadiusKm * math.asin(math.sqrt(h));
}
