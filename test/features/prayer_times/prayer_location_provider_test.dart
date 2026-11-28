import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/core/settings/app_settings.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/features/prayer_times/data/prayer_times_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  Future<ProviderContainer> containerFor(String? districtId) async {
    final container = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(
          InMemorySettingsRepository(AppSettings(districtId: districtId)),
        ),
        districtsProvider.overrideWithValue(await loadBundledDistricts()),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('uses the chosen district', () async {
    final c = await containerFor('sylhet');
    expect(c.read(prayerLocationProvider).latitude, closeTo(24.89, 0.01));
  });

  test('falls back to Dhaka before a choice or for an unknown id', () async {
    for (final id in [null, 'atlantis']) {
      final c = await containerFor(id);
      expect(c.read(prayerLocationProvider).latitude, closeTo(23.71, 0.01));
    }
  });

  test('changing the district recalculates the location', () async {
    final c = await containerFor('dhaka');
    await c.read(appSettingsProvider.notifier).setDistrict('rangpur');
    expect(c.read(prayerLocationProvider).latitude, closeTo(25.76, 0.01));
  });
}
