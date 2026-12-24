import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:deensathi/core/settings/app_settings.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/features/prayer_times/presentation/controllers/home_widget_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  Future<(ProviderContainer, FakeHomeWidgetService)> start(
    DateTime now, {
    bool supported = true,
    String language = 'bn',
    Map<String, String> remote = const {},
    AppSettings? settings,
  }) async {
    final service = FakeHomeWidgetService(isSupported: supported);
    final c = ProviderContainer(
      overrides: [
        ...await fixedDayOverrides(
          now,
          language: language,
          homeWidget: service,
        ),
        widgetNowProvider.overrideWithValue(() => now),
        remoteConfigSourceProvider.overrideWithValue(
          StaticRemoteConfigSource(remote),
        ),
        if (settings != null)
          appSettingsProvider.overrideWithBuild((_, _) => settings),
      ],
    );
    addTearDown(c.dispose);
    c.listen(homeWidgetSyncProvider, (_, _) {});
    await c.read(homeWidgetPayloadProvider.future);
    await pumpEventQueue();
    return (c, service);
  }

  List<dynamic> steps(Map<String, dynamic> p) => p['steps'] as List<dynamic>;

  test('Ramadan afternoon in Bangla: counts to Iftar', () async {
    final (_, service) = await start(DateTime(2027, 2, 15, 15, 30));
    final payload = service.last!;
    final first = steps(payload).first as Map<String, dynamic>;
    expect(first['label'], 'ইফতারের বাকি');
    expect(first['event'], startsWith('ইফতার সন্ধ্যা '));
    expect(first['place'], 'ঢাকা · ৭ রমজান');
    expect(first['highlight'], 2);
    expect(first['nextLabel'], 'পরবর্তী: আসর');
    expect(payload['prayers'], hasLength(5));
    expect(first['times'], hasLength(5));
  });

  test('other months in English: counts to the next prayer', () async {
    final (_, service) = await start(
      DateTime(2026, 12, 24, 10),
      language: 'en',
    );
    final first = steps(service.last!).first as Map<String, dynamic>;
    expect(first['label'], 'Next: Dhuhr');
    expect(first['event'], startsWith('Dhuhr 11:'));
  });

  test('30 days are prepared, in order', () async {
    final now = DateTime(2027, 2, 9);
    final (_, service) = await start(now);
    final ends = [
      for (final s in steps(service.last!)) (s as Map)['until'] as int,
    ];
    expect(ends, [...ends]..sort());
    expect(
      DateTime.fromMillisecondsSinceEpoch(ends.last),
      DateTime(2027, 2, 9 + 30),
    );
  });

  test('switched off: only the message is sent', () async {
    final (_, service) = await start(
      DateTime(2027, 2, 9),
      remote: {'feature_widget': 'false'},
    );
    expect(service.last!['message'], 'এই ফিচার এখন বন্ধ আছে');
    expect(steps(service.last!), isEmpty);
  });

  test('nothing is sent when unsupported or before onboarding', () async {
    final (_, web) = await start(DateTime(2027, 2, 9), supported: false);
    expect(web.updates, isEmpty);

    final (_, fresh) = await start(
      DateTime(2027, 2, 9),
      settings: const AppSettings(),
    );
    expect(fresh.updates, isEmpty);
  });

  test('a new district is sent to the widgets', () async {
    final (c, service) = await start(DateTime(2027, 2, 9));
    await c.read(appSettingsProvider.notifier).setDistrict('sylhet');
    await c.read(homeWidgetPayloadProvider.future);
    await pumpEventQueue();
    final first = steps(service.last!).first as Map<String, dynamic>;
    expect(first['place'], startsWith('সিলেট'));
  });
}
