import 'package:deensathi/features/prayer_times/data/prayer_times_providers.dart';
import 'package:deensathi/features/prayer_times/data/repositories/adhan_prayer_times_repository.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_calculation_settings.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_location.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _dhaka = PrayerLocation(latitude: 23.8103, longitude: 90.4125);

/// Bangladesh wall-clock minutes since midnight (UTC+6, no DST), so the
/// tests pass whatever time zone the test machine is in.
int _bdMinutes(DateTime t) {
  final bd = t.toUtc().add(const Duration(hours: 6));
  return bd.hour * 60 + bd.minute;
}

Future<PrayerSchedule> _schedule(
  DateTime date, {
  PrayerCalculationSettings settings =
      const PrayerCalculationSettings.bangladesh(),
  PrayerLocation location = _dhaka,
}) async {
  final repository = AdhanPrayerTimesRepository(
    location: location,
    settings: settings,
  );
  return (await repository.scheduleFor(date)).getOrThrow();
}

void main() {
  final firstRoza2026 = DateTime(2026, 2, 19);

  test('Dhaka is within 2 minutes of the Islamic Foundation table', () async {
    // Islamic Foundation, Dhaka, 19 Feb 2026: Sehri ends 5:12, Iftar 5:58.
    // Closing the last minutes is done by Remote Config district offsets.
    final schedule = await _schedule(firstRoza2026);
    expect(_bdMinutes(schedule.sehriEnd), closeTo(5 * 60 + 12, 2));
    expect(_bdMinutes(schedule.iftar), closeTo(17 * 60 + 58, 2));
  });

  test('Sehri ends at Fajr and Iftar is at Maghrib', () async {
    final schedule = await _schedule(firstRoza2026);
    expect(schedule.sehriEnd, schedule.times[Prayer.fajr]);
    expect(schedule.iftar, schedule.times[Prayer.maghrib]);
  });

  test('times are in order through the day', () async {
    final schedule = await _schedule(firstRoza2026);
    final ordered = Prayer.values.map((p) => schedule.times[p]!).toList();
    for (var i = 1; i < ordered.length; i++) {
      expect(ordered[i].isAfter(ordered[i - 1]), isTrue);
    }
  });

  test('schedule date is the requested calendar day', () async {
    final schedule = await _schedule(DateTime(2027, 2, 9, 15, 30));
    expect(schedule.date, DateTime(2027, 2, 9));
  });

  test('Hanafi Asr is later than Shafi Asr', () async {
    final hanafi = await _schedule(firstRoza2026);
    final shafi = await _schedule(
      firstRoza2026,
      settings: const PrayerCalculationSettings.bangladesh().copyWith(
        madhab: AsrMadhab.shafi,
      ),
    );
    expect(hanafi.times[Prayer.asr]!.isAfter(shafi.times[Prayer.asr]!), isTrue);
  });

  test('Muslim World League uses a different Isha angle', () async {
    final karachi = await _schedule(firstRoza2026);
    final mwl = await _schedule(
      firstRoza2026,
      settings: const PrayerCalculationSettings.bangladesh().copyWith(
        method: CalculationMethodType.muslimWorldLeague,
      ),
    );
    expect(mwl.times[Prayer.fajr], karachi.times[Prayer.fajr]);
    expect(
      mwl.times[Prayer.isha]!.isBefore(karachi.times[Prayer.isha]!),
      isTrue,
    );
  });

  test('minute adjustments shift only their prayer', () async {
    final base = await _schedule(firstRoza2026);
    final adjusted = await _schedule(
      firstRoza2026,
      settings: const PrayerCalculationSettings.bangladesh().copyWith(
        adjustmentMinutes: {Prayer.fajr: -1, Prayer.maghrib: 2},
      ),
    );
    Duration shift(Prayer p) => adjusted.times[p]!.difference(base.times[p]!);
    expect(shift(Prayer.fajr), const Duration(minutes: -1));
    expect(shift(Prayer.maghrib), const Duration(minutes: 2));
    expect(shift(Prayer.dhuhr), Duration.zero);
    expect(adjusted.sehriEnd, adjusted.times[Prayer.fajr]);
    expect(adjusted.iftar, adjusted.times[Prayer.maghrib]);
  });

  test('provider builds the adhan repository for the chosen location', () {
    const chittagong = PrayerLocation(latitude: 22.3569, longitude: 91.7832);
    final container = ProviderContainer(
      overrides: [
        prayerLocationProvider.overrideWithValue(chittagong),
        prayerCalculationSettingsProvider.overrideWithValue(
          const PrayerCalculationSettings.bangladesh(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final repository = container.read(prayerTimesRepositoryProvider);
    expect(repository, isA<AdhanPrayerTimesRepository>());
    expect((repository as AdhanPrayerTimesRepository).location, chittagong);
  });
}
