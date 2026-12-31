import 'package:deensathi/app/router/app_router.dart';
import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/features/home/presentation/widgets/countdown_card.dart';
import 'package:deensathi/features/home/presentation/widgets/home_header.dart';
import 'package:deensathi/features/home/presentation/widgets/home_layout.dart';
import 'package:deensathi/features/home/presentation/widgets/last_nights_card.dart';
import 'package:deensathi/features/home/presentation/widgets/prayer_list_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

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

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _pump(
  WidgetTester tester,
  DateTime now, {
  Size size = const Size(390, 844),
  Map<String, String> remote = const {},
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final overrides = await tester.runAsync(() => fixedDayOverrides(now));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...overrides!,
        remoteConfigSourceProvider.overrideWithValue(
          StaticRemoteConfigSource(remote),
        ),
      ],
      child: const _App(),
    ),
  );
  await _settle(tester);
}

void main() {
  // Ramadan starts on 9 Feb 2027, so 1 March is the 21st fast.
  final night22 = DateTime(2027, 3, 1, 20);

  group('Last 10 nights', () {
    testWidgets('odd night: number, pill and the dua', (tester) async {
      await _pump(tester, DateTime(2027, 3, 2, 20));
      expect(find.text('আজ রমজানের ২৩তম রাত'), findsOneWidget);
      expect(find.text('বিজোড় রাত'), findsOneWidget);
      expect(find.text('লাইলাতুল কদরের দোয়া'), findsOneWidget);
    });

    testWidgets('even night has no pill', (tester) async {
      await _pump(tester, night22);
      expect(find.text('আজ রমজানের ২২তম রাত'), findsOneWidget);
      expect(find.text('বিজোড় রাত'), findsNothing);
    });

    testWidgets('hidden earlier in Ramadan and when switched off', (
      tester,
    ) async {
      await _pump(tester, DateTime(2027, 2, 20, 20));
      expect(find.byType(LastNightsCard), findsNothing);
    });

    testWidgets('hidden when switched off', (tester) async {
      await _pump(tester, night22, remote: {FlagKeys.last10Nights: 'false'});
      expect(find.byType(LastNightsCard), findsNothing);
    });

    testWidgets('no dua button while duas are off', (tester) async {
      await _pump(tester, night22, remote: {FlagKeys.duas: 'false'});
      expect(find.byType(LastNightsCard), findsOneWidget);
      expect(find.text('লাইলাতুল কদরের দোয়া'), findsNothing);
    });
  });

  group('Layouts', () {
    test('chosen by window size', () {
      expect(HomeLayout.of(const Size(375, 667)), HomeLayout.compact);
      expect(HomeLayout.of(const Size(390, 844)), HomeLayout.phone);
      expect(HomeLayout.of(const Size(600, 500)), HomeLayout.wide);
      expect(
        HomeLayout.of(const Size(600, 900), textScale: 2),
        HomeLayout.phone,
      );
    });

    testWidgets('iPhone SE: the next prayer shows without scrolling', (
      tester,
    ) async {
      await _pump(tester, DateTime(2027, 2, 9, 15), size: const Size(375, 667));
      final nav = tester.getTopLeft(find.byType(NavigationBar)).dy;
      expect(tester.getBottomLeft(find.text('পরবর্তী')).dy, lessThan(nav));
    });

    for (final size in const [Size(360, 640), Size(390, 844)]) {
      testWidgets('the date and countdown stay while the rest scrolls, $size', (
        tester,
      ) async {
        await _pump(tester, DateTime(2027, 2, 9, 15), size: size);
        final header = tester.getRect(find.byType(HomeHeader));
        final countdown = tester.getRect(find.byType(CountdownCard));
        final prayers = tester.getTopLeft(find.byType(PrayerListCard)).dy;

        await tester.drag(find.byType(ListView), const Offset(0, -150));
        await _settle(tester);
        expect(tester.getRect(find.byType(HomeHeader)), header);
        expect(tester.getRect(find.byType(CountdownCard)), countdown);
        expect(
          tester.getTopLeft(find.byType(PrayerListCard)).dy,
          lessThan(prayers),
        );
      });
    }

    testWidgets('large text: the countdown scrolls with the rest', (
      tester,
    ) async {
      await _pump(tester, night22, textScale: 2);
      final before = tester.getTopLeft(find.byType(CountdownCard)).dy;
      await tester.drag(find.byType(ListView), const Offset(0, -100));
      await _settle(tester);
      expect(
        tester.getTopLeft(find.byType(CountdownCard)).dy,
        lessThan(before),
      );
    });

    testWidgets('tablet: countdown and prayers side by side', (tester) async {
      await _pump(tester, night22, size: const Size(800, 1100));
      final countdown = tester.getRect(find.byType(CountdownCard));
      final prayers = tester.getRect(find.byType(PrayerListCard));
      expect(prayers.left, greaterThan(countdown.right));
    });

    testWidgets('desktop: labelled sidebar, content at most 1160 wide', (
      tester,
    ) async {
      await _pump(tester, night22, size: const Size(1600, 900));
      final rail = find.byType(NavigationRail);
      expect(tester.widget<NavigationRail>(rail).extended, isTrue);
      expect(tester.getSize(rail).width, 240);
      final left = tester.getRect(find.byType(CountdownCard)).left;
      final right = tester.getRect(find.byType(PrayerListCard)).right;
      expect(right - left, lessThanOrEqualTo(1160));
    });

    // The highlighted row is the widest one, and each prayer's differs.
    for (final size in const [Size(360, 640), Size(800, 600)]) {
      testWidgets('every prayer fits as the next one, $size', (tester) async {
        for (final hour in [2, 10, 14, 17, 18]) {
          await _pump(tester, DateTime(2026, 11, 29, hour), size: size);
          await tester.scrollUntilVisible(find.text('পরবর্তী'), 100);
          expect(tester.takeException(), isNull, reason: 'at $hour:00');
          await tester.pumpWidget(const SizedBox());
        }
      });
    }

    for (final scale in const [1.15, 1.3, 1.5]) {
      testWidgets('no overflow at text size $scale, 360x640 and 390x844', (
        tester,
      ) async {
        for (final size in const [Size(360, 640), Size(390, 844)]) {
          await _pump(tester, night22, size: size, textScale: scale);
          expect(tester.takeException(), isNull, reason: '$size');
          await tester.pumpWidget(const SizedBox());
        }
      });
    }

    for (final size in const [Size(360, 640), Size(375, 667), Size(600, 900)]) {
      testWidgets('no overflow at 200% text, $size', (tester) async {
        await _pump(tester, night22, size: size, textScale: 2);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
