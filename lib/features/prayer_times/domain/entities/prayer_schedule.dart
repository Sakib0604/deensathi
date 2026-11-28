/// Domain layer: plain Dart, no Flutter or Firebase imports.
enum Prayer { fajr, sunrise, dhuhr, asr, maghrib, isha }

enum FastingEvent { sehriEnd, iftar }

class PrayerSchedule {
  const PrayerSchedule({
    required this.date,
    required this.times,
    required this.sehriEnd,
    required this.iftar,
  });

  final DateTime date;
  final Map<Prayer, DateTime> times;
  final DateTime sehriEnd;
  final DateTime iftar;

  /// The next of the five daily prayers after [now] (sunrise is skipped),
  /// or null after Isha.
  Prayer? nextPrayer(DateTime now) {
    for (final prayer in Prayer.values) {
      if (prayer == Prayer.sunrise) continue;
      final at = times[prayer];
      if (at != null && at.isAfter(now)) return prayer;
    }
    return null;
  }

  /// What the countdown card counts down to: Sehri end before dawn,
  /// Iftar during the fast, or null after Iftar (the card then shows
  /// tomorrow's Sehri from the next day's schedule).
  ({FastingEvent event, DateTime at})? nextFastingEvent(DateTime now) {
    if (now.isBefore(sehriEnd)) {
      return (event: FastingEvent.sehriEnd, at: sehriEnd);
    }
    if (now.isBefore(iftar)) {
      return (event: FastingEvent.iftar, at: iftar);
    }
    return null;
  }
}
