import 'package:deensathi/features/prayer_times/domain/entities/prayer_calculation_settings.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';

/// What the user changed in Prayer-time settings. Null = use the default.
/// Minute adjustments add to the district calibration from Remote Config.
class PrayerUserSettings {
  const PrayerUserSettings({
    this.method,
    this.madhab,
    this.adjustments = const {},
  });

  /// Prayers the user may shift by hand (Sehri follows Fajr, Iftar follows
  /// Maghrib).
  static const List<Prayer> adjustable = [
    Prayer.fajr,
    Prayer.maghrib,
    Prayer.isha,
  ];
  static const int maxAdjustment = 10;

  final CalculationMethodType? method;
  final AsrMadhab? madhab;
  final Map<Prayer, int> adjustments;

  int adjustmentFor(Prayer prayer) => adjustments[prayer] ?? 0;

  bool get hasAdjustments => adjustments.values.any((m) => m != 0);

  PrayerUserSettings withMethod(CalculationMethodType value) =>
      PrayerUserSettings(
        method: value,
        madhab: madhab,
        adjustments: adjustments,
      );

  PrayerUserSettings withMadhab(AsrMadhab value) => PrayerUserSettings(
    method: method,
    madhab: value,
    adjustments: adjustments,
  );

  PrayerUserSettings adjust(Prayer prayer, int delta) {
    if (!adjustable.contains(prayer)) return this;
    final next = (adjustmentFor(prayer) + delta).clamp(
      -maxAdjustment,
      maxAdjustment,
    );
    return PrayerUserSettings(
      method: method,
      madhab: madhab,
      adjustments: {...adjustments, prayer: next}
        ..removeWhere((_, m) => m == 0),
    );
  }

  /// Final settings: [base] (Bangladesh defaults + district calibration)
  /// with the user's choices on top.
  PrayerCalculationSettings applyTo(PrayerCalculationSettings base) {
    final merged = {...base.adjustmentMinutes};
    for (final entry in adjustments.entries) {
      merged[entry.key] = (merged[entry.key] ?? 0) + entry.value;
    }
    return base.copyWith(
      method: method,
      madhab: madhab,
      adjustmentMinutes: merged,
    );
  }
}
