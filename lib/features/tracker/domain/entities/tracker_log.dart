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

/// One item on one date (midnight).
typedef Tick = (DateTime, TrackerItem);

/// Ticked items per calendar date (midnight). Dates, not Ramadan day
/// numbers, so an announced change of the Ramadan start keeps it correct.
class TrackerLog {
  const TrackerLog([this.byDate = const {}]);

  factory TrackerLog.of(Iterable<Tick> ticks) {
    final byDate = <DateTime, Set<TrackerItem>>{};
    for (final (date, item) in ticks) {
      (byDate[date] ??= {}).add(item);
    }
    return TrackerLog(byDate);
  }

  final Map<DateTime, Set<TrackerItem>> byDate;

  Set<TrackerItem> itemsOn(DateTime date) => byDate[_dateOnly(date)] ?? {};

  bool has(Tick tick) => itemsOn(tick.$1).contains(tick.$2);

  /// Everything ticked, day by day.
  Set<Tick> get ticks => {
    for (final MapEntry(key: date, value: items) in byDate.entries)
      for (final item in items) (date, item),
  };

  TrackerLog toggled(DateTime date, TrackerItem item) {
    final tick = (_dateOnly(date), item);
    return TrackerLog.of(
      has(tick) ? ticks.difference({tick}) : {...ticks, tick},
    );
  }

  /// This phone's log brought in step with the online copy: [online] decides,
  /// except for the ticks in [changedHere], which it hasn't got yet.
  TrackerLog mergedWith(Set<Tick> online, {required Set<Tick> changedHere}) =>
      TrackerLog.of({
        ...online.difference(changedHere),
        ...changedHere.where(has),
      });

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
