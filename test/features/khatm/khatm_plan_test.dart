import 'package:deensathi/features/khatm/domain/entities/khatm_plan.dart';
import 'package:deensathi/features/khatm/domain/quran_pages.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('day 1 target is 21 pages so 30 days cover all 604', () {
    const plan = KhatmPlan(pagesByDay: {});
    expect(plan.targetFor(1), 21);
    expect(plan.evenDailyTarget, 21);
    expect(plan.evenDailyTarget * 30, greaterThanOrEqualTo(604));
  });

  test('missed days spread the shortfall over the days left', () {
    const plan = KhatmPlan(pagesByDay: {1: 21});
    // Days 2–6 skipped: 583 pages left over the 24 days from day 7.
    expect(plan.targetFor(7), (583 / 24).ceil());
    expect(plan.targetFor(7), 25);
    expect(plan.targetFor(7), greaterThan(plan.targetFor(2)));
  });

  test('reading ahead lowers later targets', () {
    const plan = KhatmPlan(pagesByDay: {1: 60});
    expect(plan.targetFor(2), lessThan(21));
  });

  test('on the last day the target is everything left', () {
    const plan = KhatmPlan(pagesByDay: {1: 500});
    expect(plan.targetFor(30), 104);
  });

  test('pages are capped at 604 in total', () {
    final plan = const KhatmPlan(pagesByDay: {1: 600}).withPages(2, 50);
    expect(plan.pagesOn(2), 4);
    expect(plan.pagesRead, 604);
    expect(plan.isComplete, isTrue);
    expect(plan.targetFor(3), 0);
    expect(plan.withPages(2, -5).pagesOn(2), 0);
  });

  test('day status: done, short, today, upcoming', () {
    const plan = KhatmPlan(pagesByDay: {1: 21, 2: 5, 3: 30});
    expect(plan.statusOf(1, today: 3), KhatmDayStatus.done);
    expect(plan.statusOf(2, today: 3), KhatmDayStatus.short);
    expect(plan.statusOf(3, today: 3), KhatmDayStatus.done);
    expect(plan.statusOf(4, today: 3), KhatmDayStatus.upcoming);
    expect(
      const KhatmPlan(pagesByDay: {}).statusOf(3, today: 3),
      KhatmDayStatus.today,
    );
    expect(plan.statusOf(1, today: null), KhatmDayStatus.upcoming);
  });

  test('next page and its para', () {
    expect(const KhatmPlan(pagesByDay: {}).nextPage, 1);
    expect(const KhatmPlan(pagesByDay: {}).nextJuz, 1);
    expect(const KhatmPlan(pagesByDay: {1: 21}).nextJuz, 2);
    expect(const KhatmPlan(pagesByDay: {1: 604}).nextPage, 604);
  });

  test('juz table: 30 increasing starts inside 604 pages', () {
    expect(QuranPages.juzStartPages, hasLength(30));
    expect(QuranPages.juzStartPages.first, 1);
    for (var i = 1; i < 30; i++) {
      expect(
        QuranPages.juzStartPages[i],
        greaterThan(QuranPages.juzStartPages[i - 1]),
      );
    }
    expect(QuranPages.juzOfPage(604), 30);
    expect(QuranPages.juzOfPage(582), 30);
    expect(QuranPages.juzOfPage(581), 29);
  });
}
