/// Where prayer times are calculated for. Plain coordinates only: the
/// district name and how it was chosen belong to the location feature.
class PrayerLocation {
  const PrayerLocation({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  @override
  bool operator ==(Object other) =>
      other is PrayerLocation &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}
