import 'package:adhan_dart/adhan_dart.dart' as adhan;
import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_calculation_settings.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_location.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:deensathi/features/prayer_times/domain/repositories/prayer_times_repository.dart';

/// Calculates prayer times on the device with adhan_dart (no network).
///
/// Times are returned in the device's local time zone. The countdown compares
/// instants, so it stays correct anywhere; displayed clock times match the
/// location as long as the device zone does (true for GPS or a home district).
class AdhanPrayerTimesRepository implements PrayerTimesRepository {
  const AdhanPrayerTimesRepository({
    required this.location,
    required this.settings,
  });

  final PrayerLocation location;
  final PrayerCalculationSettings settings;

  @override
  Future<Result<PrayerSchedule>> scheduleFor(DateTime date) async {
    try {
      return Ok(_calculate(date));
    } on Object catch (e) {
      return Err(
        AppFailure(FailureType.unknown, message: 'Prayer calculation: $e'),
      );
    }
  }

  PrayerSchedule _calculate(DateTime date) {
    final day = DateTime.utc(date.year, date.month, date.day);
    final times = adhan.PrayerTimes(
      date: day,
      coordinates: adhan.Coordinates(location.latitude, location.longitude),
      calculationParameters: _parameters(),
    );

    final byPrayer = {
      Prayer.fajr: times.fajr.toLocal(),
      Prayer.sunrise: times.sunrise.toLocal(),
      Prayer.dhuhr: times.dhuhr.toLocal(),
      Prayer.asr: times.asr.toLocal(),
      Prayer.maghrib: times.maghrib.toLocal(),
      Prayer.isha: times.isha.toLocal(),
    };

    return PrayerSchedule(
      date: DateTime(date.year, date.month, date.day),
      times: byPrayer,
      // Islamic Foundation (since 2025): Sehri ends exactly at Fajr.
      sehriEnd: byPrayer[Prayer.fajr]!,
      iftar: byPrayer[Prayer.maghrib]!,
    );
  }

  adhan.CalculationParameters _parameters() {
    final params = switch (settings.method) {
      CalculationMethodType.karachi =>
        adhan.CalculationMethodParameters.karachi(),
      CalculationMethodType.muslimWorldLeague =>
        adhan.CalculationMethodParameters.muslimWorldLeague(),
      CalculationMethodType.ummAlQura =>
        adhan.CalculationMethodParameters.ummAlQura(),
      CalculationMethodType.isna =>
        adhan.CalculationMethodParameters.northAmerica(),
    };
    params.madhab = switch (settings.madhab) {
      AsrMadhab.hanafi => adhan.Madhab.hanafi,
      AsrMadhab.shafi => adhan.Madhab.shafi,
    };
    params.adjustments = {
      for (final prayer in Prayer.values)
        _toAdhan(prayer): settings.adjustmentMinutes[prayer] ?? 0,
    };
    return params;
  }

  static adhan.Prayer _toAdhan(Prayer prayer) => switch (prayer) {
    Prayer.fajr => adhan.Prayer.fajr,
    Prayer.sunrise => adhan.Prayer.sunrise,
    Prayer.dhuhr => adhan.Prayer.dhuhr,
    Prayer.asr => adhan.Prayer.asr,
    Prayer.maghrib => adhan.Prayer.maghrib,
    Prayer.isha => adhan.Prayer.isha,
  };
}
