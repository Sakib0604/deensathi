/// What the Ramadan tracker records each day, in display order.
/// [id] is the stored value: never change it.
enum TrackerItem {
  fast('fast'),
  fajr('fajr'),
  dhuhr('dhuhr'),
  asr('asr'),
  maghrib('maghrib'),
  isha('isha'),
  taraweeh('taraweeh'),
  quran('quran');

  const TrackerItem(this.id);

  final String id;

  static TrackerItem? fromId(String id) {
    for (final item in values) {
      if (item.id == id) return item;
    }
    return null;
  }
}

/// Ticked items per calendar date (midnight). Dates, not Ramadan day
/// numbers, so an announced change of the Ramadan start keeps it correct.
class TrackerLog {
  const TrackerLog([this.byDate = const {}]);

  final Map<DateTime, Set<TrackerItem>> byDate;

  Set<TrackerItem> itemsOn(DateTime date) => byDate[_dateOnly(date)] ?? {};

  TrackerLog toggled(DateTime date, TrackerItem item) {
    final day = _dateOnly(date);
    final items = {...itemsOn(day)};
    if (!items.remove(item)) items.add(item);
    final next = {...byDate};
    if (items.isEmpty) {
      next.remove(day);
    } else {
      next[day] = items;
    }
    return TrackerLog(next);
  }

  /// Consecutive days with the fast ticked, ending on [day]. If [day]
  /// isn't ticked yet the day isn't over, so the streak up to the day
  /// before still counts.
  int fastStreak(DateTime day) {
    var date = _dateOnly(day);
    if (!_fasted(date)) date = _previous(date);
    var streak = 0;
    while (_fasted(date)) {
      streak++;
      date = _previous(date);
    }
    return streak;
  }

  bool _fasted(DateTime date) =>
      byDate[date]?.contains(TrackerItem.fast) ?? false;

  // Calendar arithmetic, so daylight saving can't skip or repeat a day.
  static DateTime _previous(DateTime d) => DateTime(d.year, d.month, d.day - 1);

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}
