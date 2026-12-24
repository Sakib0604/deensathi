import 'package:deensathi/core/settings/app_settings.dart';
import 'package:deensathi/core/settings/settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Set in `bootstrap()` once shared_preferences is ready.
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => throw UnimplementedError(
    'settingsRepositoryProvider is set in bootstrap()',
  ),
);

/// The current settings for the whole app. Changes are applied at once and
/// saved in the background; a failed save keeps the in-memory value.
class AppSettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref
      .watch(settingsRepositoryProvider)
      .read()
      .fold(onOk: (s) => s, onErr: (_) => const AppSettings());

  Future<void> setLanguage(String code) => _update(
    state.copyWith(
      languageCode: AppSettings.languageCodes.contains(code)
          ? code
          : AppSettings.defaultLanguageCode,
    ),
  );

  Future<void> setDistrict(String districtId) =>
      _update(state.copyWith(districtId: districtId));

  Future<void> setRemindersEnabled({required bool enabled}) =>
      _update(state.copyWith(remindersEnabled: enabled));

  Future<void> setCrashReports({required bool enabled}) =>
      _update(state.copyWith(crashReports: enabled));

  Future<void> completeOnboarding({required bool remindersEnabled}) => _update(
    state.copyWith(remindersEnabled: remindersEnabled, hasOnboarded: true),
  );

  Future<void> _update(AppSettings next) async {
    state = next;
    await ref.read(settingsRepositoryProvider).save(next);
  }
}

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);
