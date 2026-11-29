import 'package:deensathi/core/calendar/hijri_date.dart';
import 'package:deensathi/features/home/presentation/controllers/home_controller.dart';
import 'package:deensathi/features/prayer_times/presentation/controllers/timetable_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

Future<ProviderContainer> _container(
  DateTime now, {
  String district = 'dhaka',
}) async {
  final container = ProviderContainer(
    overrides: await fixedDayOverrides(now, districtId: district),
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('Home', () {
    test('before Ramadan: Hijri date, no Ramadan day', () async {
      final c = await _container(DateTime(2026, 11, 29, 10));
      final data = await c.read(homeControllerProvider.future);
      expect(data.hijri, const HijriDate(1448, 6, 17));
      expect(data.isRamadan, isFalse);
      expect(data.district?.id, 'dhaka');
      expect(data.schedules.tomorrow.date, DateTime(2026, 11, 30));
    });

    test('in Ramadan: day number matches the Hijri date', () async {
      final c = await _container(DateTime(2027, 2, 12, 10));
      final data = await c.read(homeControllerProvider.future);
      expect(data.ramadanDay, 4);
      expect(data.hijri, const HijriDate(1448, 9, 4));
    });
  });

  group('Timetable', () {
    test('30 days from 9 Feb 2027 for the chosen district', () async {
      final c = await _container(DateTime(2026, 11, 29), district: 'sylhet');
      final data = await c.read(timetableControllerProvider.future);
      expect(data.hijriYear, 1448);
      expect(data.rows, hasLength(30));
      expect(data.rows.first.date, DateTime(2027, 2, 9));
      expect(data.rows.last.date, DateTime(2027, 3, 10));
      expect(data.district?.id, 'sylhet');
      expect(data.ashra, 0);
      expect(data.rows.any((r) => r.isToday), isFalse);
    });

    test('Sehri gets earlier and Iftar later through the month', () async {
      final c = await _container(DateTime(2026, 11, 29));
      final rows = (await c.read(timetableControllerProvider.future)).rows;
      int minutes(DateTime t) => t.hour * 60 + t.minute;
      expect(
        minutes(rows.last.sehriEnd),
        lessThan(minutes(rows.first.sehriEnd)),
      );
      expect(minutes(rows.last.iftar), greaterThan(minutes(rows.first.iftar)));
    });

    test('opens on the ten days containing today; tabs switch', () async {
      final c = await _container(DateTime(2027, 2, 25)); // day 17
      final data = await c.read(timetableControllerProvider.future);
      expect(data.ashra, 1);
      expect(data.visibleRows.first.day, 11);
      expect(data.visibleRows.singleWhere((r) => r.isToday).day, 17);

      c.read(timetableControllerProvider.notifier).selectAshra(2);
      final changed = c.read(timetableControllerProvider).value!;
      expect(changed.visibleRows.map((r) => r.day), [
        for (var d = 21; d <= 30; d++) d,
      ]);
    });
  });
}
