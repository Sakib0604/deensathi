import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:deensathi/features/khatm/data/repositories/prefs_khatm_repository.dart';
import 'package:deensathi/features/khatm/presentation/controllers/khatm_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../support/fakes.dart';

void main() {
  late InMemoryKhatmRepository repository;

  Future<ProviderContainer> container(
    DateTime now, {
    Map<DateTime, int>? log,
    Map<String, String> remote = const {},
  }) async {
    repository = InMemoryKhatmRepository(log);
    final c = ProviderContainer(
      overrides: [
        ...await fixedDayOverrides(now, khatm: repository),
        remoteConfigSourceProvider.overrideWithValue(
          StaticRemoteConfigSource(remote),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('before Ramadan: no day, nothing can be logged', () async {
    final c = await container(DateTime(2026, 11, 29));
    final state = c.read(khatmControllerProvider);
    expect(state.isRamadan, isFalse);
    expect(state.todayTarget, 21);
    expect(state.canAddPage, isFalse);
    await c.read(khatmControllerProvider.notifier).addPage();
    expect(repository.log, isEmpty);
  });

  test('in Ramadan: pages are saved under today\'s date', () async {
    final c = await container(DateTime(2027, 2, 10, 9)); // day 2
    final notifier = c.read(khatmControllerProvider.notifier);
    await notifier.addPage();
    await notifier.addPage();
    await notifier.removePage();
    final state = c.read(khatmControllerProvider);
    expect(state.today, 2);
    expect(state.todayPages, 1);
    expect(repository.log, {DateTime(2027, 2, 10): 1});
  });

  test('a stored log maps onto Ramadan days and drives the target', () async {
    final c = await container(
      DateTime(2027, 2, 11), // day 3
      log: {DateTime(2027, 2, 9): 21, DateTime(2026, 12, 1): 50},
    );
    final state = c.read(khatmControllerProvider);
    expect(state.plan.pagesRead, 21, reason: 'pre-Ramadan reading ignored');
    expect(state.todayTarget, (583 / 28).ceil());
  });

  test('an announced later start keeps reading on its real date', () async {
    final c = await container(
      DateTime(2027, 2, 11),
      log: {DateTime(2027, 2, 10): 20},
      remote: {
        ...AppFlags.defaultValues,
        FlagKeys.ramadanStartBd: '2027-02-10',
      },
    );
    final state = c.read(khatmControllerProvider);
    expect(state.today, 2);
    expect(state.plan.pagesOn(1), 20);
  });

  test('prefs repository round-trips the log and skips zero days', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: PrefsKhatmRepository.keys,
      ),
    );
    final repo = PrefsKhatmRepository(prefs);
    expect(repo.readLog().getOrThrow(), isEmpty);
    await repo.saveLog({DateTime(2027, 2, 9): 21, DateTime(2027, 2, 10): 0});
    expect(repo.readLog().getOrThrow(), {DateTime(2027, 2, 9): 21});
  });

  test('feature switch reaches the flags', () async {
    final c = await container(
      DateTime(2027, 2, 10),
      remote: {FlagKeys.khatmPlanner: 'false'},
    );
    expect(c.read(featureFlagsProvider).khatmPlanner, isFalse);
  });
}
