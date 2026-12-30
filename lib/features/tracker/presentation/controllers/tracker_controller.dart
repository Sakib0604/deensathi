import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/calendar/ramadan_period.dart';
import 'package:deensathi/features/tracker/data/tracker_providers.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_log.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TrackerState {
  const TrackerState({
    required this.period,
    required this.log,
    this.today,
    this.selectedDay,
  });

  final RamadanPeriod period;
  final TrackerLog log;

  /// Today's Ramadan day (1–30), or null before Ramadan.
  final int? today;

  /// The day being viewed (≤ [today]), or null before Ramadan.
  final int? selectedDay;

  bool get isRamadan => today != null;

  bool get isViewingToday => selectedDay != null && selectedDay == today;

  /// Only days up to today can be ticked.
  bool canSelect(int day) => today != null && day >= 1 && day <= today!;

  Set<TrackerItem> get selectedItems => selectedDay == null
      ? const {}
      : log.itemsOn(period.dateOfDay(selectedDay!));

  int get doneCount => selectedItems.length;

  static final int totalCount = TrackerItem.values.length;

  /// Fasting streak up to today.
  int get streak =>
      today == null ? 0 : log.fastStreak(period.dateOfDay(today!));
}

/// Ramadan tracker: today's checklist (or an earlier day's), saved per date.
class TrackerController extends Notifier<TrackerState> {
  @override
  TrackerState build() {
    final period = ref.watch(ramadanPeriodProvider);
    final today = period.dayNumberOf(ref.watch(todayProvider));
    final log = ref
        .watch(trackerRepositoryProvider)
        .readLog()
        .fold(onOk: (log) => log, onErr: (_) => const TrackerLog());
    return TrackerState(
      period: period,
      log: log,
      today: today,
      selectedDay: today,
    );
  }

  void selectDay(int day) {
    if (!state.canSelect(day)) return;
    state = TrackerState(
      period: state.period,
      log: state.log,
      today: state.today,
      selectedDay: day,
    );
  }

  Future<void> toggle(TrackerItem item) async {
    final day = state.selectedDay;
    if (day == null) return;
    final log = state.log.toggled(state.period.dateOfDay(day), item);
    state = TrackerState(
      period: state.period,
      log: log,
      today: state.today,
      selectedDay: day,
    );
    await ref.read(trackerRepositoryProvider).saveLog(log);
  }
}

final trackerControllerProvider =
    NotifierProvider<TrackerController, TrackerState>(TrackerController.new);
