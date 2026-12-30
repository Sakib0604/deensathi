import 'dart:async';

import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:deensathi/features/home/presentation/controllers/home_controller.dart';
import 'package:deensathi/features/prayer_times/data/prayer_times_providers.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

class _LiveSource implements RemoteConfigSource {
  Map<String, String> values = {};
  final _changes = StreamController<void>.broadcast();

  void publish(Map<String, String> next) {
    values = next;
    _changes.add(null);
  }

  @override
  Map<String, String> current() => values;

  @override
  Stream<void> get changes => _changes.stream;
}

void main() {
  late _LiveSource source;

  Future<ProviderContainer> container(DateTime now) async {
    source = _LiveSource();
    final c = ProviderContainer(
      overrides: [
        ...await fixedDayOverrides(now),
        remoteConfigSourceProvider.overrideWithValue(source),
      ],
    );
    addTearDown(c.dispose);
    c.listen(featureFlagsProvider, (_, _) {});
    return c;
  }

  Future<void> publish(Map<String, String> values) async {
    source.publish(values);
    await Future<void>.delayed(Duration.zero);
  }

  test('live updates reach the flags', () async {
    final c = await container(DateTime(2026, 11, 29));
    expect(c.read(featureFlagsProvider).qibla, isTrue);
    await publish({FlagKeys.qibla: 'false'});
    expect(c.read(featureFlagsProvider).qibla, isFalse);
  });

  test('Hijri offset moves the calculated Ramadan start', () async {
    final c = await container(DateTime(2026, 11, 29));
    expect(c.read(ramadanPeriodProvider).start, DateTime(2027, 2, 9));
    await publish({FlagKeys.hijriOffsetBd: '0'});
    expect(c.read(ramadanPeriodProvider).start, DateTime(2027, 2, 8));
  });

  test('an announced start within 3 days wins; a far one is ignored', () async {
    final c = await container(DateTime(2026, 11, 29));
    await publish({FlagKeys.ramadanStartBd: '2027-02-10'});
    expect(c.read(ramadanPeriodProvider).start, DateTime(2027, 2, 10));
    await publish({FlagKeys.ramadanStartBd: '2027-03-10'});
    expect(c.read(ramadanPeriodProvider).start, DateTime(2027, 2, 9));
  });

  test('Home shows the eve of an announced start correctly', () async {
    final c = await container(DateTime(2027, 2, 7, 12));
    await publish({FlagKeys.ramadanStartBd: '2027-02-08'});
    final data = await c.read(homeControllerProvider.future);
    expect(data.ramadanDay, isNull);
    expect((data.hijri.month, data.hijri.day), (8, 29));
  });

  test('Home header follows the announced Ramadan start', () async {
    final c = await container(DateTime(2027, 2, 10, 12));
    await publish({FlagKeys.ramadanStartBd: '2027-02-10'});
    final data = await c.read(homeControllerProvider.future);
    expect(data.ramadanDay, 1);
    expect(data.hijri.day, 1);
    expect(data.hijri.month, 9);
  });

  test('district offsets shift that district\'s prayer times', () async {
    final c = await container(DateTime(2027, 2, 9));
    final repository = c.read(prayerTimesRepositoryProvider);
    final before = (await repository.scheduleFor(
      DateTime(2027, 2, 9),
    )).getOrThrow();

    await publish({
      FlagKeys.districtOffsets: '{"dhaka":{"fajr":-1,"maghrib":2}}',
    });
    expect(c.read(prayerCalculationSettingsProvider).adjustmentMinutes, {
      Prayer.fajr: -1,
      Prayer.maghrib: 2,
    });
    final after =
        (await c
                .read(prayerTimesRepositoryProvider)
                .scheduleFor(DateTime(2027, 2, 9)))
            .getOrThrow();
    expect(
      after.sehriEnd.difference(before.sehriEnd),
      const Duration(minutes: -1),
    );
    expect(after.iftar.difference(before.iftar), const Duration(minutes: 2));
  });

  test('offsets for another district change nothing here', () async {
    final c = await container(DateTime(2027, 2, 9));
    await publish({FlagKeys.districtOffsets: '{"sylhet":{"fajr":-3}}'});
    expect(
      c.read(prayerCalculationSettingsProvider).adjustmentMinutes,
      isEmpty,
    );
  });
}
