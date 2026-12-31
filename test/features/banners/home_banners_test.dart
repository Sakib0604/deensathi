import 'dart:convert';

import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:deensathi/core/constants/app_urls.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/platform/install/install_platform.dart';
import 'package:deensathi/core/platform/links/link_opener.dart';
import 'package:deensathi/features/banners/domain/entities/banner_rules.dart';
import 'package:deensathi/features/banners/presentation/widgets/home_banners_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

final _notice = jsonEncode({
  'bn': 'আজ রাতে চাঁদ দেখা কমিটির সভা',
  'en': 'The moon-sighting committee meets tonight',
});

Future<(InMemoryBannerRepository, FakeLinkOpener)> _pump(
  WidgetTester tester, {
  String language = 'bn',
  String announcement = '',
  bool getAppOn = true,
  InstallPlatform platform = InstallPlatform.app,
  BannerDismissals dismissals = const BannerDismissals(),
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(375, 667);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final repo = InMemoryBannerRepository(dismissals);
  final links = FakeLinkOpener();
  final overrides = await tester.runAsync(
    () => fixedDayOverrides(
      DateTime(2027, 1, 20, 10),
      language: language,
      banners: repo,
      installPlatform: platform,
    ),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...overrides!,
        linkOpenerProvider.overrideWithValue(links),
        remoteConfigSourceProvider.overrideWithValue(
          StaticRemoteConfigSource({
            ...AppFlags.defaultValues,
            FlagKeys.announcementBanner: announcement,
            FlagKeys.getAndroidAppBanner: '$getAppOn',
          }),
        ),
      ],
      child: MaterialApp(
        locale: Locale(language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: ListView(children: const [HomeBannersView()])),
      ),
    ),
  );
  await tester.pump();
  return (repo, links);
}

void main() {
  testWidgets('announcement in the app language; closing remembers it', (
    tester,
  ) async {
    final (repo, _) = await _pump(tester, announcement: _notice);
    expect(find.text('আজ রাতে চাঁদ দেখা কমিটির সভা'), findsOneWidget);

    await tester.tap(find.byTooltip('বন্ধ করুন'));
    await tester.pump();
    expect(find.text('আজ রাতে চাঁদ দেখা কমিটির সভা'), findsNothing);
    expect(repo.dismissals.announcementKey, isNotNull);
  });

  testWidgets('a closed announcement stays closed; English text', (
    tester,
  ) async {
    await _pump(
      tester,
      language: 'en',
      announcement: jsonEncode({'bn': 'নতুন', 'en': 'New notice'}),
      dismissals: BannerDismissals(
        announcementKey: BannerRules.keyOf(
          const Announcement(
            bn: 'আজ রাতে চাঁদ দেখা কমিটির সভা',
            en: 'The moon-sighting committee meets tonight',
          ),
        ),
      ),
    );
    expect(find.text('New notice'), findsOneWidget);
  });

  testWidgets('Android browser: Get the app opens Google Play', (tester) async {
    final (repo, links) = await _pump(
      tester,
      platform: InstallPlatform.androidBrowser,
    );
    expect(find.text('রিমাইন্ডারের জন্য অ্যাপটি নিন'), findsOneWidget);
    await tester.tap(find.text('Google Play-তে দেখুন'));
    await tester.pump();
    expect(links.opened, [AppUrls.playStore]);

    await tester.tap(find.byTooltip('বন্ধ করুন'));
    await tester.pump();
    expect(find.text('রিমাইন্ডারের জন্য অ্যাপটি নিন'), findsNothing);
    expect(repo.dismissals.getAppDismissedOn, DateTime(2027, 1, 20));
  });

  testWidgets('installed app, desktop, or switched off: no Get the app', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.byType(Card), findsNothing);
    expect(find.text('রিমাইন্ডারের জন্য অ্যাপটি নিন'), findsNothing);

    await _pump(tester, platform: InstallPlatform.desktopBrowser);
    expect(find.text('রিমাইন্ডারের জন্য অ্যাপটি নিন'), findsNothing);

    await _pump(
      tester,
      platform: InstallPlatform.androidBrowser,
      getAppOn: false,
    );
    expect(find.text('রিমাইন্ডারের জন্য অ্যাপটি নিন'), findsNothing);
  });

  testWidgets('both banners survive 200% text on a small phone', (
    tester,
  ) async {
    await _pump(
      tester,
      announcement: _notice,
      platform: InstallPlatform.androidBrowser,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    expect(find.byTooltip('বন্ধ করুন'), findsNWidgets(2));
  });
}
