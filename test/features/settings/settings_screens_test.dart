import 'package:deensathi/app/router/app_router.dart';
import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/platform/crash/crash_reporter.dart';
import 'package:deensathi/core/platform/links/link_opener.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_calculation_settings.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fakes.dart';

class _App extends ConsumerWidget {
  const _App();

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    locale: Locale(ref.watch(appSettingsProvider).languageCode),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    routerConfig: ref.watch(appRouterProvider),
  );
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

class _Harness {
  _Harness(this.container, this.prayer);

  final ProviderContainer container;
  final InMemoryPrayerUserSettingsRepository prayer;
}

Future<_Harness> _open(
  WidgetTester tester,
  String location, {
  Map<String, String> remote = const {},
  FakeLinkOpener? links,
  CrashReporter crash = const NoCrashReporter(),
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final prayer = InMemoryPrayerUserSettingsRepository();
  final overrides = await tester.runAsync(
    () => fixedDayOverrides(
      DateTime(2026, 11, 29, 10),
      prayer: prayer,
      crash: crash,
    ),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...overrides!,
        ...quranOverrides(InMemoryQuranPrefsRepository()),
        linkOpenerProvider.overrideWithValue(links ?? FakeLinkOpener()),
        remoteConfigSourceProvider.overrideWithValue(
          StaticRemoteConfigSource({...AppFlags.defaultValues, ...remote}),
        ),
      ],
      child: const _App(),
    ),
  );
  await _settle(tester);
  final element = tester.element(find.byType(Scaffold).first);
  GoRouter.of(element).go(location);
  await _settle(tester);
  return _Harness(ProviderScope.containerOf(element), prayer);
}

void main() {
  testWidgets('More: working tiles, "soon" tiles, switches respected', (
    tester,
  ) async {
    await _open(tester, RoutePaths.more, remote: {FlagKeys.qibla: 'false'});
    expect(find.text('রমজান সময়সূচি'), findsOneWidget);
    expect(find.text('খতম পরিকল্পনা'), findsOneWidget);
    expect(find.text('কিবলা'), findsNothing, reason: 'switched off');
    expect(find.text('তাসবিহ'), findsOneWidget);
    expect(find.text('শীঘ্রই'), findsOneWidget); // zakat
    expect(find.text('গ্রুপ খতম'), findsNothing);
    expect(find.text('তথ্যসূত্র ও গোপনীয়তা'), findsOneWidget);

    await tester.tap(find.text('তাসবিহ'));
    await _settle(tester);
    expect(find.text('সুবহানাল্লাহ'), findsOneWidget, reason: 'tasbih opened');
  });

  testWidgets('Home chip → location → save changes the district', (
    tester,
  ) async {
    final h = await _open(tester, RoutePaths.home);
    await tester.tap(find.text('ঢাকা'));
    await _settle(tester);
    expect(find.text('আপনার এলাকা বেছে নিন'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'syl');
    await _settle(tester);
    await tester.tap(find.text('সিলেট'));
    await tester.tap(find.text('সংরক্ষণ করুন'));
    await _settle(tester);
    expect(h.container.read(appSettingsProvider).districtId, 'sylhet');
    expect(find.text('সিলেট'), findsOneWidget, reason: 'Home chip updated');
  });

  testWidgets('Settings: language switch to English', (tester) async {
    final h = await _open(tester, RoutePaths.settings);
    expect(find.text('করাচি'), findsOneWidget);
    expect(find.text('হানাফি'), findsOneWidget);
    await tester.tap(find.text('ভাষা'));
    await _settle(tester);
    await tester.tap(find.text('English').last);
    await _settle(tester);
    expect(h.container.read(appSettingsProvider).languageCode, 'en');
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('Settings: crash reports are on and can be turned off', (
    tester,
  ) async {
    final h = await _open(
      tester,
      RoutePaths.settings,
      crash: FakeCrashReporter(),
    );
    expect(h.container.read(appSettingsProvider).crashReports, isTrue);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await _settle(tester);
    await tester.tap(find.text('ক্র্যাশ রিপোর্ট পাঠান'));
    await _settle(tester);
    expect(h.container.read(appSettingsProvider).crashReports, isFalse);
  });

  testWidgets('Settings: no crash report switch where unsupported (web)', (
    tester,
  ) async {
    await _open(tester, RoutePaths.settings);
    expect(find.text('ক্র্যাশ রিপোর্ট পাঠান'), findsNothing);
  });

  testWidgets('Prayer settings: method, madhab, adjustment', (tester) async {
    final h = await _open(tester, RoutePaths.settingsPrayer);
    await tester.tap(find.text('মুসলিম ওয়ার্ল্ড লীগ'));
    await tester.tap(find.text('শাফেয়ি ও অন্যান্য'));
    await tester.tap(find.byTooltip('মাগরিব এক মিনিট বাড়ান'));
    await tester.tap(find.byTooltip('মাগরিব এক মিনিট বাড়ান'));
    await _settle(tester);
    expect(h.prayer.saved.method, CalculationMethodType.muslimWorldLeague);
    expect(h.prayer.saved.madhab, AsrMadhab.shafi);
    expect(h.prayer.saved.adjustmentFor(Prayer.maghrib), 2);
    expect(find.text('+২'), findsOneWidget);
  });

  testWidgets('Sources: real versions and licence page', (tester) async {
    await _open(tester, RoutePaths.sources);
    expect(find.text('Tanzil Quran Text (Uthmani)'), findsOneWidget);
    expect(find.text('Dr. Abu Bakr Muhammad Zakaria'), findsOneWidget);
    expect(find.textContaining('সংস্করণ ১.১.১'), findsOneWidget);
    expect(find.textContaining('সংস্করণ ১.১.৪'), findsOneWidget);
    expect(find.textContaining('সংস্করণ ১.১.২'), findsOneWidget);
    // Scroll the row clear of the bottom navigation bar, then open it.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await _settle(tester);
    await tester.tap(find.text('ওপেন সোর্স লাইসেন্স'));
    await _settle(tester);
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('Sources: links open in the browser', (tester) async {
    final links = FakeLinkOpener();
    await _open(tester, RoutePaths.sources, links: links);
    await tester.tap(find.text('https://tanzil.net'));
    await _settle(tester);
    expect(links.opened, ['https://tanzil.net']);
  });

  testWidgets('Sources: a failed link says to copy it', (tester) async {
    await _open(
      tester,
      RoutePaths.sources,
      links: FakeLinkOpener(succeeds: false),
    );
    await tester.tap(find.text('https://quranenc.com'));
    await _settle(tester);
    expect(find.text('লিংকটি খোলা যায়নি। কপি করে নিন।'), findsOneWidget);
  });
}
