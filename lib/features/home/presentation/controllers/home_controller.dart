import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/calendar/hijri_date.dart';
import 'package:deensathi/core/calendar/last_ten_nights.dart';
import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/features/prayer_times/data/prayer_times_providers.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeData {
  const HomeData({
    required this.schedules,
    required this.hijri,
    required this.date,
    this.district,
    this.ramadanDay,
  });

  final DaySchedules schedules;
  final HijriDate hijri;
  final DateTime date;
  final District? district;

  /// 1–30 during Ramadan, otherwise null.
  final int? ramadanDay;

  bool get isRamadan => ramadanDay != null;

  /// The night (21–30) Last 10 nights mode shows at [now], or null.
  int? lastNightAt(DateTime now) => LastTenNights.tonight(
    ramadanDay: ramadanDay,
    now: now,
    fajr: schedules.today.sehriEnd,
    maghrib: schedules.today.iftar,
  );
}

/// Screen logic for Home. Rebuilds when the day, district or calculation
/// settings change; the countdown widgets tick on their own.
class HomeController extends AsyncNotifier<HomeData> {
  @override
  Future<HomeData> build() async {
    final today = ref.watch(todayProvider);
    final repository = ref.watch(prayerTimesRepositoryProvider);
    final hijri = ref.watch(todayHijriProvider);
    final ramadan = ref.watch(ramadanPeriodProvider);
    final district = ref.watch(selectedDistrictProvider);

    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final todayResult = await repository.scheduleFor(today);
    final tomorrowResult = await repository.scheduleFor(tomorrow);
    final ramadanDay = ramadan.dayNumberOf(today);
    return HomeData(
      // A failure becomes the AsyncError state shown by AsyncValueView.
      schedules: DaySchedules(
        today: todayResult.getOrThrow(),
        tomorrow: tomorrowResult.getOrThrow(),
      ),
      // In Ramadan the date follows the (possibly announced) Ramadan start,
      // so the header and the countdown always agree.
      hijri: ramadanDay == null
          ? hijri
          : HijriDate(ramadan.hijriYear, HijriDate.ramadan, ramadanDay),
      date: today,
      district: district,
      ramadanDay: ramadanDay,
    );
  }

  void retry() => ref.invalidateSelf();
}

final homeControllerProvider = AsyncNotifierProvider<HomeController, HomeData>(
  HomeController.new,
);
