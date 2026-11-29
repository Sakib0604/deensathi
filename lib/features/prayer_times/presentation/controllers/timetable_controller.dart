import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/calendar/ramadan_period.dart';
import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/features/prayer_times/data/prayer_times_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TimetableRow {
  const TimetableRow({
    required this.day,
    required this.date,
    required this.sehriEnd,
    required this.iftar,
    required this.isToday,
  });

  /// Ramadan day, 1–30.
  final int day;
  final DateTime date;
  final DateTime sehriEnd;
  final DateTime iftar;
  final bool isToday;
}

class TimetableData {
  const TimetableData({
    required this.hijriYear,
    required this.rows,
    required this.ashra,
    this.district,
  });

  final int hijriYear;
  final List<TimetableRow> rows;
  final District? district;

  /// Selected ten-day part: 0, 1 or 2.
  final int ashra;

  List<TimetableRow> get visibleRows =>
      rows.skip(ashra * 10).take(10).toList(growable: false);

  TimetableData withAshra(int value) => TimetableData(
    hijriYear: hijriYear,
    rows: rows,
    ashra: value.clamp(0, 2),
    district: district,
  );
}

/// Sehri and Iftar for all 30 days of the current or next Ramadan, for the
/// chosen district. Opens on the ten days that contain today.
class TimetableController extends AsyncNotifier<TimetableData> {
  @override
  Future<TimetableData> build() async {
    final today = ref.watch(todayProvider);
    final period = ref.watch(ramadanPeriodProvider);
    final repository = ref.watch(prayerTimesRepositoryProvider);
    final district = ref.watch(selectedDistrictProvider);

    final rows = <TimetableRow>[];
    for (var day = 1; day <= RamadanPeriod.days; day++) {
      final date = period.dateOfDay(day);
      final schedule = (await repository.scheduleFor(date)).getOrThrow();
      rows.add(
        TimetableRow(
          day: day,
          date: date,
          sehriEnd: schedule.sehriEnd,
          iftar: schedule.iftar,
          isToday: date == today,
        ),
      );
    }
    final todayNumber = period.dayNumberOf(today);
    return TimetableData(
      hijriYear: period.hijriYear,
      rows: rows,
      district: district,
      ashra: todayNumber == null ? 0 : RamadanPeriod.ashraOf(todayNumber),
    );
  }

  void selectAshra(int ashra) {
    final data = state.value;
    if (data != null) state = AsyncData(data.withAshra(ashra));
  }

  void retry() => ref.invalidateSelf();
}

final timetableControllerProvider =
    AsyncNotifierProvider.autoDispose<TimetableController, TimetableData>(
      TimetableController.new,
    );
