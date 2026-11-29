import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/calendar/ramadan_period.dart';
import 'package:deensathi/features/khatm/data/khatm_providers.dart';
import 'package:deensathi/features/khatm/domain/entities/khatm_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class KhatmState {
  const KhatmState({
    required this.plan,
    required this.period,
    required this.log,
    this.today,
  });

  final KhatmPlan plan;
  final RamadanPeriod period;

  /// Pages per calendar date, as stored.
  final Map<DateTime, int> log;

  /// Today's Ramadan day (1–30), or null outside Ramadan.
  final int? today;

  bool get isRamadan => today != null;
  int get todayPages => today == null ? 0 : plan.pagesOn(today!);
  int get todayTarget =>
      today == null ? plan.evenDailyTarget : plan.targetFor(today!);
  bool get canAddPage => isRamadan && todayPages < plan.maxPagesOn(today!);
  bool get canRemovePage => isRamadan && todayPages > 0;
}

/// Ramadan khatm: map the dated reading log onto Ramadan days, and record
/// today's pages.
class KhatmController extends Notifier<KhatmState> {
  @override
  KhatmState build() {
    final period = ref.watch(ramadanPeriodProvider);
    final today = ref.watch(todayProvider);
    final log = ref
        .watch(khatmRepositoryProvider)
        .readLog()
        .fold(onOk: (log) => log, onErr: (_) => const <DateTime, int>{});
    return _stateFor(log, period, period.dayNumberOf(today));
  }

  Future<void> addPage() => _changeToday(1);

  Future<void> removePage() => _changeToday(-1);

  Future<void> _changeToday(int delta) async {
    final day = state.today;
    if (day == null) return;
    final plan = state.plan.withPages(day, state.plan.pagesOn(day) + delta);
    final date = state.period.dateOfDay(day);
    final log = {...state.log, date: plan.pagesOn(day)};
    state = _stateFor(log, state.period, day);
    await ref.read(khatmRepositoryProvider).saveLog(log);
  }

  static KhatmState _stateFor(
    Map<DateTime, int> log,
    RamadanPeriod period,
    int? today,
  ) {
    final pagesByDay = <int, int>{};
    for (final entry in log.entries) {
      final day = period.dayNumberOf(entry.key);
      if (day != null) pagesByDay[day] = entry.value;
    }
    return KhatmState(
      plan: KhatmPlan(pagesByDay: pagesByDay, days: RamadanPeriod.days),
      period: period,
      log: log,
      today: today,
    );
  }
}

final khatmControllerProvider = NotifierProvider<KhatmController, KhatmState>(
  KhatmController.new,
);
