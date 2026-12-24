/// The last ten nights of Ramadan (21–30).
///
/// An Islamic night comes before its day: the 21st night starts at Maghrib
/// on the 20th fast and ends at Fajr on the 21st.
abstract final class LastTenNights {
  static const int first = 21;
  static const int last = 30;

  static List<int> get nights => [for (var n = first; n <= last; n++) n];

  /// The night to show on Ramadan day [ramadanDay], or null when the last
  /// ten nights aren't on. Between Fajr and Maghrib it is the coming night,
  /// once the first of the ten has passed.
  static int? tonight({
    required int? ramadanDay,
    required DateTime now,
    required DateTime fajr,
    required DateTime maghrib,
  }) {
    if (ramadanDay == null) return null;
    final startsTheTen = ramadanDay == first - 1;
    if (startsTheTen && now.isBefore(maghrib)) return null;
    final night = now.isBefore(fajr) ? ramadanDay : ramadanDay + 1;
    return night >= first && night <= last ? night : null;
  }

  /// Odd nights, when Laylatul Qadr is sought.
  static bool isOdd(int night) => night.isOdd;
}
