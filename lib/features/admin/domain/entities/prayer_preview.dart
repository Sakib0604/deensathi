import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';

/// Bangladesh clock times of one day in one district, before any correction,
/// wherever the panel is opened.
class PrayerPreview {
  const PrayerPreview(this._times);

  factory PrayerPreview.of(PrayerSchedule schedule) => PrayerPreview({
    for (final e in schedule.times.entries)
      e.key: e.value.toUtc().add(_bangladesh),
  });

  static const Duration _bangladesh = Duration(hours: 6);

  final Map<Prayer, DateTime> _times;

  DateTime at(Prayer p, [int offset = 0]) =>
      _times[p]!.add(Duration(minutes: offset));
}
