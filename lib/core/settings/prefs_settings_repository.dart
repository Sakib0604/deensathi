import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/settings/app_settings.dart';
import 'package:deensathi/core/settings/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Settings in shared_preferences (localStorage on web).
class PrefsSettingsRepository implements SettingsRepository {
  const PrefsSettingsRepository(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const String _language = 'settings.language';
  static const String _district = 'settings.district';
  static const String _reminders = 'settings.reminders';
  static const String _onboarded = 'settings.onboarded';
  static const String _crashReports = 'settings.crash_reports';
  static const Set<String> keys = {
    _language,
    _district,
    _reminders,
    _onboarded,
    _crashReports,
  };

  @override
  Result<AppSettings> read() {
    try {
      final language = _prefs.getString(_language);
      return Ok(
        AppSettings(
          languageCode: AppSettings.languageCodes.contains(language)
              ? language!
              : AppSettings.defaultLanguageCode,
          districtId: _prefs.getString(_district),
          remindersEnabled: _prefs.getBool(_reminders) ?? false,
          hasOnboarded: _prefs.getBool(_onboarded) ?? false,
          crashReports: _prefs.getBool(_crashReports) ?? true,
        ),
      );
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Settings read: $e'));
    }
  }

  @override
  Future<Result<void>> save(AppSettings settings) async {
    try {
      await _prefs.setString(_language, settings.languageCode);
      final district = settings.districtId;
      if (district == null) {
        await _prefs.remove(_district);
      } else {
        await _prefs.setString(_district, district);
      }
      await _prefs.setBool(_reminders, settings.remindersEnabled);
      await _prefs.setBool(_onboarded, settings.hasOnboarded);
      await _prefs.setBool(_crashReports, settings.crashReports);
      return const Ok(null);
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Settings save: $e'));
    }
  }
}
