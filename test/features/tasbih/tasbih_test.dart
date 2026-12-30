import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/tasbih/data/repositories/prefs_tasbih_repository.dart';
import 'package:deensathi/features/tasbih/domain/entities/tasbih_state.dart';
import 'package:deensathi/features/tasbih/presentation/controllers/tasbih_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../support/fakes.dart';

void main() {
  final day1 = DateTime(2027, 2, 9);
  final day2 = DateTime(2027, 2, 10);

  group('TasbihState', () {
    test('taps count per dhikr and add to the day\'s total', () {
      var s = TasbihState(date: day1);
      for (var i = 0; i < 33; i++) {
        s = s.tapped(Dhikr.subhanallah, DateTime(2027, 2, 9, 21));
      }
      s = s.tapped(Dhikr.allahuAkbar, day1);
      expect(s.countOf(Dhikr.subhanallah), 33);
      expect(s.isDone(Dhikr.subhanallah), isTrue);
      expect(s.isDone(Dhikr.allahuAkbar), isFalse);
      expect(s.todayTotal, 34);
    });

    test('reset clears one dhikr but keeps the total', () {
      final s = TasbihState(date: day1)
          .tapped(Dhikr.subhanallah, day1)
          .tapped(Dhikr.alhamdulillah, day1)
          .reset(Dhikr.subhanallah);
      expect(s.countOf(Dhikr.subhanallah), 0);
      expect(s.countOf(Dhikr.alhamdulillah), 1);
      expect(s.todayTotal, 2);
    });

    test('a new day starts the total again; counts stay', () {
      final s = TasbihState(date: day1).tapped(Dhikr.subhanallah, day1);
      expect(s.on(day2).todayTotal, 0);
      expect(s.on(day2).countOf(Dhikr.subhanallah), 1);
      expect(s.tapped(Dhikr.subhanallah, day2).todayTotal, 1);
    });
  });

  group('controller', () {
    Future<(ProviderContainer, InMemoryTasbihRepository)> container(
      DateTime now, [
      TasbihState? stored,
    ]) async {
      final repo = InMemoryTasbihRepository(stored);
      final c = ProviderContainer(
        overrides: await fixedDayOverrides(now, tasbih: repo),
      );
      addTearDown(c.dispose);
      return (c, repo);
    }

    test('taps and resets the selected dhikr, saving each time', () async {
      final (c, repo) = await container(day1);
      final notifier = c.read(tasbihControllerProvider.notifier);
      await notifier.tap();
      notifier.select(Dhikr.allahuAkbar);
      await notifier.tap();
      await notifier.tap();
      expect(c.read(tasbihControllerProvider).count, 2);
      await notifier.reset();
      expect(repo.state!.countOf(Dhikr.allahuAkbar), 0);
      expect(repo.state!.countOf(Dhikr.subhanallah), 1);
      expect(repo.state!.todayTotal, 3);
    });

    test('yesterday\'s total doesn\'t show today', () async {
      final (c, _) = await container(
        day2,
        TasbihState(date: day1, counts: {Dhikr.subhanallah: 5}, todayTotal: 5),
      );
      final view = c.read(tasbihControllerProvider);
      expect(view.counter.todayTotal, 0);
      expect(view.count, 5);
    });
  });

  group('prefs repository', () {
    late SharedPreferencesWithCache prefs;

    setUp(() async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      prefs = await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(
          allowList: PrefsTasbihRepository.keys,
        ),
      );
    });

    test('round-trips', () async {
      final repo = PrefsTasbihRepository(prefs);
      expect(repo.read().getOrThrow(), isNull);
      final state = TasbihState(
        date: day1,
        counts: {Dhikr.alhamdulillah: 12},
        todayTotal: 45,
      );
      await repo.save(state);
      final back = repo.read().getOrThrow()!;
      expect(back.date, day1);
      expect(back.counts, {Dhikr.alhamdulillah: 12});
      expect(back.todayTotal, 45);
    });

    test('corrupt data is an error, not a crash', () async {
      await prefs.setString('tasbih.state', '{oops');
      expect(PrefsTasbihRepository(prefs).read(), isA<Err<TasbihState?>>());
    });
  });
}
