import 'package:deensathi/app/router/app_router.dart';
import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:deensathi/core/constants/app_urls.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/platform/links/link_opener.dart';
import 'package:deensathi/core/platform/web_app/web_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

class _Links implements LinkOpener {
  final List<String> opened = [];

  @override
  Future<bool> open(String url) async {
    opened.add(url);
    return true;
  }
}

class _App extends ConsumerWidget {
  const _App();

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    locale: const Locale('bn'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    routerConfig: ref.watch(appRouterProvider),
  );
}

const _android = 'অ্যান্ড্রয়েড অ্যাপ নিন';
const _iphone = 'হোম স্ক্রিনে যোগ করুন';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late _Links links;

  Future<void> pump(
    WidgetTester tester,
    InstallHint? hint, {
    String banner = 'true',
    double textScale = 1,
  }) async {
    links = _Links();
    tester.view.physicalSize = const Size(375, 900);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final overrides = await tester.runAsync(
      () => fixedDayOverrides(DateTime(2027, 1, 20, 9)),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...overrides!,
          installHintProvider.overrideWithValue(hint),
          linkOpenerProvider.overrideWithValue(links),
          remoteConfigSourceProvider.overrideWithValue(
            StaticRemoteConfigSource({FlagKeys.getAndroidAppBanner: banner}),
          ),
        ],
        child: const _App(),
      ),
    );
    await _settle(tester);
  }

  Future<void> openMore(WidgetTester tester) async {
    await tester.tap(find.text('আরও'));
    await _settle(tester);
  }

  testWidgets('nothing in the apps and on computers', (tester) async {
    await pump(tester, null);
    expect(find.text(_android), findsNothing);
    expect(find.text(_iphone), findsNothing);
  });

  testWidgets('Android: opens the store; closed for good, kept in More', (
    tester,
  ) async {
    await pump(tester, InstallHint.androidApp);
    await tester.tap(find.text(_android));
    await _settle(tester);
    expect(links.opened, [AppUrls.playStore]);
    await tester.tap(find.byTooltip('ঘোষণা সরান'));
    await _settle(tester);
    expect(find.text(_android), findsNothing);
    await openMore(tester);
    expect(find.text(_android), findsOneWidget);
  });

  testWidgets('Android: gone with its feature switch', (tester) async {
    await pump(tester, InstallHint.androidApp, banner: 'false');
    expect(find.text(_android), findsNothing);
    await openMore(tester);
    expect(find.text(_android), findsNothing);
  });

  testWidgets('iPhone: opens the guide, whatever the Android switch says', (
    tester,
  ) async {
    await pump(tester, InstallHint.homeScreen, banner: 'false');
    await tester.tap(find.text(_iphone));
    await _settle(tester);
    expect(find.textContaining('Add to Home Screen'), findsOneWidget);
    expect(find.textContaining('রিমাইন্ডার নেই'), findsOneWidget);
  });

  testWidgets('fits at 200% text', (tester) async {
    await pump(tester, InstallHint.homeScreen, textScale: 2);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(_App)),
    );
    container.read(appRouterProvider).go(RoutePaths.install);
    await _settle(tester);
    expect(tester.takeException(), isNull);
  });
}
