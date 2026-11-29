import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';

/// Calculation methods the app offers. Bangladesh uses [karachi]; other
/// countries default to [muslimWorldLeague] until per-country defaults land.
enum CalculationMethodType { karachi, muslimWorldLeague, ummAlQura, isna }

/// Asr shadow rule: Hanafi (shadow ×2, Bangladesh default) or Shafi (×1).
enum AsrMadhab { hanafi, shafi }

/// How prayer times are calculated. [adjustmentMinutes] are per-prayer
/// minute offsets (e.g. Islamic Foundation calibration from Remote Config);
/// they are data, never hard-coded in the calculator.
class PrayerCalculationSettings {
  const PrayerCalculationSettings({
    required this.method,
    required this.madhab,
    this.adjustmentMinutes = const {},
  });

  /// Bangladesh defaults: Karachi (18°/18°), Hanafi Asr, no offsets.
  const PrayerCalculationSettings.bangladesh()
    : method = CalculationMethodType.karachi,
      madhab = AsrMadhab.hanafi,
      adjustmentMinutes = const {};

  final CalculationMethodType method;
  final AsrMadhab madhab;
  final Map<Prayer, int> adjustmentMinutes;

  PrayerCalculationSettings copyWith({
    CalculationMethodType? method,
    AsrMadhab? madhab,
    Map<Prayer, int>? adjustmentMinutes,
  }) => PrayerCalculationSettings(
    method: method ?? this.method,
    madhab: madhab ?? this.madhab,
    adjustmentMinutes: adjustmentMinutes ?? this.adjustmentMinutes,
  );
}
