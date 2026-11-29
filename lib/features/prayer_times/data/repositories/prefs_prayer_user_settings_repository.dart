import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_calculation_settings.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_user_settings.dart';
import 'package:deensathi/features/prayer_times/domain/repositories/prayer_user_settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrefsPrayerUserSettingsRepository
    implements PrayerUserSettingsRepository {
  const PrefsPrayerUserSettingsRepository(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const String _method = 'prayer.method';
  static const String _madhab = 'prayer.madhab';
  static String _adjust(Prayer p) => 'prayer.adjust.${p.name}';
  static final Set<String> keys = {
    _method,
    _madhab,
    for (final p in PrayerUserSettings.adjustable) _adjust(p),
  };

  @override
  Result<PrayerUserSettings> read() {
    try {
      return Ok(
        PrayerUserSettings(
          method: CalculationMethodType.values
              .asNameMap()[_prefs.getString(_method)],
          madhab: AsrMadhab.values.asNameMap()[_prefs.getString(_madhab)],
          adjustments: {
            for (final p in PrayerUserSettings.adjustable)
              if ((_prefs.getInt(_adjust(p)) ?? 0) != 0)
                p: _prefs
                    .getInt(_adjust(p))!
                    .clamp(
                      -PrayerUserSettings.maxAdjustment,
                      PrayerUserSettings.maxAdjustment,
                    ),
          },
        ),
      );
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Prayer prefs: $e'));
    }
  }

  @override
  Future<Result<void>> save(PrayerUserSettings settings) async {
    try {
      final method = settings.method;
      final madhab = settings.madhab;
      if (method == null) {
        await _prefs.remove(_method);
      } else {
        await _prefs.setString(_method, method.name);
      }
      if (madhab == null) {
        await _prefs.remove(_madhab);
      } else {
        await _prefs.setString(_madhab, madhab.name);
      }
      for (final p in PrayerUserSettings.adjustable) {
        final m = settings.adjustmentFor(p);
        if (m == 0) {
          await _prefs.remove(_adjust(p));
        } else {
          await _prefs.setInt(_adjust(p), m);
        }
      }
      return const Ok(null);
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Prayer prefs: $e'));
    }
  }
}
