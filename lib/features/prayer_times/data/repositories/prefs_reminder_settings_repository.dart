import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/prayer_times/domain/entities/reminder_plan.dart';
import 'package:deensathi/features/prayer_times/domain/repositories/reminder_settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrefsReminderSettingsRepository implements ReminderSettingsRepository {
  const PrefsReminderSettingsRepository(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const String _sehri = 'reminders.sehri';
  static const String _iftar = 'reminders.iftar';
  static const String _prayers = 'reminders.prayers';
  static const Set<String> keys = {_sehri, _iftar, _prayers};

  @override
  Result<ReminderSettings> read() {
    try {
      const d = ReminderSettings();
      return Ok(
        ReminderSettings(
          sehri: _prefs.getBool(_sehri) ?? d.sehri,
          iftar: _prefs.getBool(_iftar) ?? d.iftar,
          prayers: _prefs.getBool(_prayers) ?? d.prayers,
        ),
      );
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Reminders: $e'));
    }
  }

  @override
  Future<Result<void>> save(ReminderSettings settings) async {
    try {
      await _prefs.setBool(_sehri, settings.sehri);
      await _prefs.setBool(_iftar, settings.iftar);
      await _prefs.setBool(_prayers, settings.prayers);
      return const Ok(null);
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Reminders: $e'));
    }
  }
}
