import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/tracker/data/repositories/prefs_tracker_repository.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_log.dart';
import 'package:deensathi/features/tracker/presentation/controllers/tracker_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../support/fakes.dart';

void main() {
  late InMemoryTrackerRepository repository;

  Future<ProviderContainer> container(
    DateTime now, {
    TrackerLog log = const TrackerLog(),
    Map<String, String> remote = const {},
  }) async {
    repository = InMemoryTrackerRepository(log);
    final c = ProviderContainer(
      overrides: [
        ...await fixedDayOverrides(now, tracker: repository),
        remoteConfigSourceProvider.overrideWithValue(
          StaticRemoteConfigSource(remote),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('before Ramadan nothing can be ticked', () async {
    final c = await container(DateTime(2026, 11, 29));
    final state = c.read(trackerControllerProvider);
    expect(state.isRamadan, isFalse);
    expect(state.selectedDay, isNull);
    expect(state.period.start, DateTime(2027, 2, 9));
    await c.read(trackerControllerProvider.notifier).toggle(TrackerItem.fast);
    expect(repository.log.byDate, isEmpty);
  });

  test('ticks are saved under the selected day\'s date', () async {
    final c = await container(DateTime(2027, 2, 11, 22)); // day 3
    final notifier = c.read(trackerControllerProvider.notifier);
    await notifier.toggle(TrackerItem.fast);
    await notifier.toggle(TrackerItem.taraweeh);
    expect(c.read(trackerControllerProvider).doneCount, 2);
    expect(c.read(trackerControllerProvider).isViewingToday, isTrue);

    notifier.selectDay(1);
    await notifier.toggle(TrackerItem.fast);
    expect(repository.log.byDate, {
      DateTime(2027, 2, 11): {TrackerItem.fast, TrackerItem.taraweeh},
      DateTime(2027, 2, 9): {TrackerItem.fast},
    });
    expect(c.read(trackerControllerProvider).isViewingToday, isFalse);
  });

  test('future days can\'t be selected', () async {
    final c = await container(DateTime(2027, 2, 11)); // day 3
    c.read(trackerControllerProvider.notifier).selectDay(4);
    expect(c.read(trackerControllerProvider).selectedDay, 3);
  });

  test('streak runs up to today', () async {
    final c = await container(
      DateTime(2027, 2, 11),
      log: const TrackerLog()
          .toggled(DateTime(2027, 2, 9), TrackerItem.fast)
          .toggled(DateTime(2027, 2, 10), TrackerItem.fast),
    );
    expect(c.read(trackerControllerProvider).streak, 2);
  });

  test('an announced later start keeps ticks on their real dates', () async {
    final c = await container(
      DateTime(2027, 2, 11),
      log: const TrackerLog().toggled(DateTime(2027, 2, 10), TrackerItem.fast),
      remote: {
        ...AppFlags.defaultValues,
        FlagKeys.ramadanStartBd: '2027-02-10',
      },
    );
    final notifier = c.read(trackerControllerProvider.notifier);
    expect(c.read(trackerControllerProvider).today, 2);
    notifier.selectDay(1);
    expect(c.read(trackerControllerProvider).selectedItems, {TrackerItem.fast});
  });

  group('prefs repository', () {
    late SharedPreferencesWithCache prefs;

    setUp(() async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      prefs = await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(
          allowList: PrefsTrackerRepository.keys,
        ),
      );
    });

    test('round-trips the log', () async {
      final repo = PrefsTrackerRepository(prefs);
      expect(repo.readLog().getOrThrow().byDate, isEmpty);
      final log = const TrackerLog()
          .toggled(DateTime(2027, 2, 9), TrackerItem.isha)
          .toggled(DateTime(2027, 2, 9), TrackerItem.fast);
      await repo.saveLog(log);
      expect(prefs.getString('tracker.log'), '{"2027-02-09":["fast","isha"]}');
      expect(repo.readLog().getOrThrow().byDate, log.byDate);
    });

    test('skips unknown items and bad dates', () async {
      await prefs.setString(
        'tracker.log',
        '{"2027-02-09":["fast","witr"],"nope":["fast"],"2027-02-10":["x"]}',
      );
      expect(PrefsTrackerRepository(prefs).readLog().getOrThrow().byDate, {
        DateTime(2027, 2, 9): {TrackerItem.fast},
      });
    });

    test('corrupt data is an error, not a crash', () async {
      await prefs.setString('tracker.log', '[1, 2');
      expect(PrefsTrackerRepository(prefs).readLog(), isA<Err<TrackerLog>>());
    });
  });
}
