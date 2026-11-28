import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';

/// What the rest of the app needs from prayer times. Screens depend on this
/// interface; the data layer decides how it is calculated.
abstract interface class PrayerTimesRepository {
  Future<Result<PrayerSchedule>> scheduleFor(DateTime date);
}
