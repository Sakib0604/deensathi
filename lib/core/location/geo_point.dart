/// A point on Earth in degrees. Plain Dart: used by domain rules and tests.
class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}
