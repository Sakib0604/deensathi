import 'package:deensathi/features/tracker/domain/entities/tracker_log.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final day1 = DateTime(2027, 2, 9);
  final day2 = DateTime(2027, 2, 10);
  final day3 = DateTime(2027, 2, 11);

  test('toggling adds, removes and drops empty days', () {
    var log = const TrackerLog();
    log = log.toggled(DateTime(2027, 2, 9, 21, 30), TrackerItem.fajr);
    expect(log.itemsOn(day1), {TrackerItem.fajr});
    log = log.toggled(day1, TrackerItem.fast);
    expect(log.itemsOn(day1), {TrackerItem.fajr, TrackerItem.fast});
    log = log.toggled(day1, TrackerItem.fajr).toggled(day1, TrackerItem.fast);
    expect(log.byDate, isEmpty);
  });

  test('streak counts consecutive fasts; an unticked today still counts '
      'up to yesterday', () {
    final log = const TrackerLog()
        .toggled(day1, TrackerItem.fast)
        .toggled(day2, TrackerItem.fast);
    expect(log.fastStreak(day2), 2);
    expect(log.fastStreak(day3), 2, reason: 'today not ticked yet');
    expect(log.toggled(day3, TrackerItem.fast).fastStreak(day3), 3);
  });

  test('a missed fast breaks the streak; prayers alone don\'t count', () {
    final log = const TrackerLog()
        .toggled(day1, TrackerItem.fast)
        .toggled(day2, TrackerItem.isha)
        .toggled(day3, TrackerItem.fast);
    expect(log.fastStreak(day3), 1);
    expect(const TrackerLog().fastStreak(day3), 0);
  });

  test('stored ids are stable', () {
    expect(TrackerItem.values.map((i) => i.id), [
      'fast',
      'fajr',
      'dhuhr',
      'asr',
      'maghrib',
      'isha',
      'taraweeh',
      'quran',
    ]);
    expect(TrackerItem.fromId('taraweeh'), TrackerItem.taraweeh);
    expect(TrackerItem.fromId('witr'), isNull);
  });
}
