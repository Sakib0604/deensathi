import 'package:deensathi/core/settings/app_settings.dart';
import 'package:deensathi/core/settings/prefs_settings_repository.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../support/fakes.dart';

void main() {
  group('PrefsSettingsRepository', () {
    Future<PrefsSettingsRepository> fresh() async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      final prefs = await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(
          allowList: PrefsSettingsRepository.keys,
        ),
      );
      return PrefsSettingsRepository(prefs);
    }

    test('first launch reads Bangla defaults, not onboarded', () async {
      final settings = (await fresh()).read().getOrThrow();
      expect(settings.languageCode, 'bn');
      expect(settings.districtId, isNull);
      expect(settings.hasOnboarded, isFalse);
      expect(settings.remindersEnabled, isFalse);
      expect(settings.crashReports, isTrue);
    });

    test('saves and reads back every field', () async {
      final repository = await fresh();
      await repository.save(
        const AppSettings(
          languageCode: 'en',
          districtId: 'sylhet',
          remindersEnabled: true,
          hasOnboarded: true,
          crashReports: false,
        ),
      );
      final settings = repository.read().getOrThrow();
      expect(settings.languageCode, 'en');
      expect(settings.districtId, 'sylhet');
      expect(settings.remindersEnabled, isTrue);
      expect(settings.hasOnboarded, isTrue);
      expect(settings.crashReports, isFalse);
    });
  });

  group('AppSettingsNotifier', () {
    late InMemorySettingsRepository repository;
    late ProviderContainer container;

    setUp(() {
      repository = InMemorySettingsRepository();
      container = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
      );
    });
    tearDown(() => container.dispose());

    AppSettingsNotifier notifier() =>
        container.read(appSettingsProvider.notifier);

    test('changes apply at once and are saved', () async {
      await notifier().setLanguage('en');
      await notifier().setDistrict('khulna');
      expect(container.read(appSettingsProvider).languageCode, 'en');
      expect(repository.saved.districtId, 'khulna');
    });

    test('an unknown language falls back to Bangla', () async {
      await notifier().setLanguage('fr');
      expect(container.read(appSettingsProvider).languageCode, 'bn');
    });

    test('completing onboarding records the reminder choice', () async {
      await notifier().completeOnboarding(remindersEnabled: true);
      expect(repository.saved.hasOnboarded, isTrue);
      expect(repository.saved.remindersEnabled, isTrue);
    });
  });
}
