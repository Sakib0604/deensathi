import 'package:deensathi/app/app.dart';
import 'package:deensathi/app/config/app_config.dart';
import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/config/firebase_remote_config_source.dart';
import 'package:deensathi/core/location/asset_district_repository.dart';
import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/core/platform/app_check/app_check.dart';
import 'package:deensathi/core/platform/crash/crash_reporter.dart';
import 'package:deensathi/core/platform/crash/crash_reporting.dart';
import 'package:deensathi/core/settings/prefs_settings_repository.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/core/theme/font_licenses.dart';
import 'package:deensathi/features/group_khatm/data/group_khatm_providers.dart';
import 'package:deensathi/features/group_khatm/data/repositories/prefs_hidden_members_repository.dart';
import 'package:deensathi/features/home/data/home_providers.dart';
import 'package:deensathi/features/home/data/repositories/prefs_closed_announcement_repository.dart';
import 'package:deensathi/features/khatm/data/khatm_providers.dart';
import 'package:deensathi/features/khatm/data/repositories/prefs_khatm_repository.dart';
import 'package:deensathi/features/prayer_times/data/prayer_times_providers.dart';
import 'package:deensathi/features/prayer_times/data/repositories/prefs_prayer_user_settings_repository.dart';
import 'package:deensathi/features/prayer_times/data/repositories/prefs_reminder_settings_repository.dart';
import 'package:deensathi/features/quran/data/quran_providers.dart';
import 'package:deensathi/features/quran/data/repositories/prefs_quran_prefs_repository.dart';
import 'package:deensathi/features/tasbih/data/repositories/prefs_tasbih_repository.dart';
import 'package:deensathi/features/tasbih/data/tasbih_providers.dart';
import 'package:deensathi/features/tracker/data/repositories/prefs_tracker_repository.dart';
import 'package:deensathi/features/tracker/data/tracker_providers.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shared startup for every flavor. Each flavor passes its own Firebase
/// project's options (staging and prod never share a project).
Future<void> bootstrap({
  required AppConfig config,
  required FirebaseOptions firebaseOptions,
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy(); // clean web URLs like /join/ABC123 (no-op on mobile)
  await Firebase.initializeApp(options: firebaseOptions);
  final crashReporter = platformCrashReporter();
  installCrashHandlers(crashReporter);
  registerFontLicenses();
  await startAppCheck();

  // Small local data the first frame needs: saved settings (language,
  // district, onboarding done) and the bundled district list.
  final prefs = await SharedPreferencesWithCache.create(
    cacheOptions: SharedPreferencesWithCacheOptions(
      allowList: {
        ...PrefsSettingsRepository.keys,
        ...PrefsKhatmRepository.keys,
        ...PrefsQuranPrefsRepository.keys,
        ...PrefsPrayerUserSettingsRepository.keys,
        ...PrefsReminderSettingsRepository.keys,
        ...PrefsTrackerRepository.keys,
        ...PrefsTasbihRepository.keys,
        ...PrefsHiddenMembersRepository.keys,
        ...PrefsClosedAnnouncementRepository.keys,
      },
    ),
  );
  final districts =
      (await AssetDistrictRepository(
        loadJson: () =>
            rootBundle.loadString(AssetDistrictRepository.assetPath),
      ).allDistricts()).fold(
        onOk: (list) => list,
        // Prayer times then fall back to Dhaka; never block startup.
        onErr: (_) => const <District>[],
      );

  // Remote values start from the built-in defaults and refresh in the
  // background, so a slow or missing network never delays the first frame.
  final remoteConfig = await FirebaseRemoteConfigSource.start(
    defaults: AppFlags.defaultValues,
    minimumFetchInterval: config.isProd
        ? const Duration(hours: 1)
        : const Duration(minutes: 1),
  );

  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        crashReporterProvider.overrideWithValue(crashReporter),
        settingsRepositoryProvider.overrideWithValue(
          PrefsSettingsRepository(prefs),
        ),
        districtsProvider.overrideWithValue(districts),
        khatmRepositoryProvider.overrideWithValue(PrefsKhatmRepository(prefs)),
        tasbihRepositoryProvider.overrideWithValue(
          PrefsTasbihRepository(prefs),
        ),
        trackerRepositoryProvider.overrideWithValue(
          PrefsTrackerRepository(prefs),
        ),
        prayerUserSettingsRepositoryProvider.overrideWithValue(
          PrefsPrayerUserSettingsRepository(prefs),
        ),
        reminderSettingsRepositoryProvider.overrideWithValue(
          PrefsReminderSettingsRepository(prefs),
        ),
        quranPrefsRepositoryProvider.overrideWithValue(
          PrefsQuranPrefsRepository(prefs),
        ),
        hiddenMembersRepositoryProvider.overrideWithValue(
          PrefsHiddenMembersRepository(prefs),
        ),
        closedAnnouncementRepositoryProvider.overrideWithValue(
          PrefsClosedAnnouncementRepository(prefs),
        ),
        remoteConfigSourceProvider.overrideWithValue(remoteConfig),
      ],
      child: const DeenSathiApp(),
    ),
  );
}
