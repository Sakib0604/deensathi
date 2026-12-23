import 'package:deensathi/features/khatm/domain/quran_pages.dart';

enum KhatmDayStatus { done, short, today, upcoming }

/// One khatm across Ramadan. Pages are recorded per Ramadan day; the daily
/// target is recalculated from what is left, so falling behind (or getting
/// ahead) spreads over the remaining days automatically.
class KhatmPlan {
  const KhatmPlan({
    required this.pagesByDay,
    this.days = 30,
    this.totalPages = QuranPages.total,
  });

  /// Ramadan day (1–[days]) → pages read that day.
  final Map<int, int> pagesByDay;
  final int days;
  final int totalPages;

  int pagesOn(int day) => pagesByDay[day] ?? 0;

  int get pagesRead => _sum(days).clamp(0, totalPages);

  bool get isComplete => pagesRead >= totalPages;

  /// Pages read on days before [day].
  int readBefore(int day) => _sum(day - 1).clamp(0, totalPages);

  /// Pages to read on [day] so the khatm still finishes on the last day.
  int targetFor(int day) {
    final remaining = totalPages - readBefore(day);
    if (remaining <= 0) return 0;
    final daysLeft = days - day + 1;
    if (daysLeft <= 0) return remaining;
    return (remaining / daysLeft).ceil();
  }

  /// Daily pages if reading starts on day 1 with nothing read.
  int get evenDailyTarget => (totalPages / days).ceil();

  /// Where to continue reading.
  int get nextPage => (pagesRead + 1).clamp(1, totalPages);
  int get nextJuz => QuranPages.juzOfPage(nextPage);

  /// Days left after [today].
  int daysLeftAfter(int today) => (days - today).clamp(0, days);

  /// [today] is the current Ramadan day, or null outside Ramadan.
  KhatmDayStatus statusOf(int day, {required int? today}) {
    if (today == null || day > today) return KhatmDayStatus.upcoming;
    // Target 0 means the khatm was already finished: nothing is owed.
    final met = pagesOn(day) >= targetFor(day);
    if (day == today) return met ? KhatmDayStatus.done : KhatmDayStatus.today;
    return met ? KhatmDayStatus.done : KhatmDayStatus.short;
  }

  /// Most pages [day] can hold without passing the end of the Quran.
  int maxPagesOn(int day) => totalPages - pagesRead + pagesOn(day);

  KhatmPlan withPages(int day, int pages) => KhatmPlan(
    pagesByDay: {...pagesByDay, day: pages.clamp(0, maxPagesOn(day))},
    days: days,
    totalPages: totalPages,
  );

  int _sum(int lastDay) {
    var sum = 0;
    for (final entry in pagesByDay.entries) {
      if (entry.key >= 1 && entry.key <= lastDay) sum += entry.value;
    }
    return sum;
  }
}
