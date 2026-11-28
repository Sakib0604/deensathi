import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:deensathi/features/prayer_times/domain/repositories/prayer_times_repository.dart';

/// TEMPORARY: fixed sample times so the home screen can be built on day 1.
/// Replaced in week 1 by `AdhanPrayerTimesRepository` (adhan_dart).
/// Never ship this to users.
class PlaceholderPrayerTimesRepository implements PrayerTimesRepository {
  @override
  Future<Result<PrayerSchedule>> scheduleFor(DateTime date) async {
    DateTime at(int h, int m) =>
        DateTime(date.year, date.month, date.day, h, m);
    return Ok(
      PrayerSchedule(
        date: date,
        sehriEnd: at(5, 8),
        iftar: at(17, 49),
        times: {
          Prayer.fajr: at(5, 8),
          Prayer.sunrise: at(6, 34),
          Prayer.dhuhr: at(12, 14),
          Prayer.asr: at(16, 9),
          Prayer.maghrib: at(17, 49),
          Prayer.isha: at(19, 3),
        },
      ),
    );
  }
}
