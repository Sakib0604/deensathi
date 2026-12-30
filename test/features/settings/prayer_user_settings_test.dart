import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:deensathi/features/prayer_times/data/prayer_times_providers.dart';
import 'package:deensathi/features/prayer_times/data/repositories/prefs_prayer_user_settings_repository.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_calculation_settings.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_user_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../support/fakes.dart';

void main() {
  test('adjustments: Fajr/Maghrib/Isha only, clamped to ±10, zero removed', () {
    var s = const PrayerUserSettings();
    s = s.adjust(Prayer.fajr, -2).adjust(Prayer.dhuhr, 5);
    expect(s.adjustments, {Prayer.fajr: -2});
    for (var i = 0; i < 20; i++) {
      s = s.adjust(Prayer.isha, 1);
    }
    expect(s.adjustmentFor(Prayer.isha), 10);
    s = s.adjust(Prayer.fajr, 2);
    expect(s.adjustments.containsKey(Prayer.fajr), isFalse);
    expect(s.hasAdjustments, isTrue);
  });

  test('user choices sit on top of the district calibration', () {
    final base = const PrayerCalculationSettings.bangladesh().copyWith(
      adjustmentMinutes: {Prayer.fajr: -1, Prayer.maghrib: 2},
    );
    final merged = const PrayerUserSettings(
      method: CalculationMethodType.muslimWorldLeague,
      adjustments: {Prayer.fajr: -2, Prayer.isha: 3},
    ).applyTo(base);
    expect(merged.method, CalculationMethodType.muslimWorldLeague);
    expect(merged.madhab, AsrMadhab.hanafi);
    expect(merged.adjustmentMinutes, {
      Prayer.fajr: -3,
      Prayer.maghrib: 2,
      Prayer.isha: 3,
    });
  });

  test('prefs repository round-trips', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: SharedPreferencesWithCacheOptions(
        allowList: PrefsPrayerUserSettingsRepository.keys,
      ),
    );
    final repo = PrefsPrayerUserSettingsRepository(prefs);
    expect(repo.read().getOrThrow().method, isNull);
    await repo.save(
      const PrayerUserSettings(
        method: CalculationMethodType.isna,
        madhab: AsrMadhab.shafi,
        adjustments: {Prayer.maghrib: 4},
      ),
    );
    final back = repo.read().getOrThrow();
    expect(back.method, CalculationMethodType.isna);
    expect(back.madhab, AsrMadhab.shafi);
    expect(back.adjustments, {Prayer.maghrib: 4});
  });

  test('provider: remote calibration + user adjustment for Dhaka', () async {
    final c = ProviderContainer(
      overrides: [
        ...await fixedDayOverrides(DateTime(2027, 2, 9)),
        remoteConfigSourceProvider.overrideWithValue(
          const StaticRemoteConfigSource({
            FlagKeys.districtOffsets: '{"dhaka":{"fajr":-1}}',
          }),
        ),
      ],
    );
    addTearDown(c.dispose);
    expect(c.read(featureFlagsProvider).offsetsFor('dhaka'), {'fajr': -1});
    await c.read(prayerUserSettingsProvider.notifier).adjust(Prayer.fajr, -2);
    await c
        .read(prayerUserSettingsProvider.notifier)
        .setMadhab(AsrMadhab.shafi);
    final settings = c.read(prayerCalculationSettingsProvider);
    expect(settings.adjustmentMinutes[Prayer.fajr], -3);
    expect(settings.madhab, AsrMadhab.shafi);
  });
}
