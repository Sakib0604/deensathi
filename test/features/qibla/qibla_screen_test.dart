import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/platform/compass/compass_service.dart';
import 'package:deensathi/features/qibla/presentation/screens/qibla_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

class _FixedCompass implements CompassService {
  const _FixedCompass(this.heading);

  final double heading;

  @override
  Stream<double>? headings() => Stream.value(heading);
}

Future<void> _pump(
  WidgetTester tester, {
  CompassService compass = const NoCompassService(),
  String districtId = 'dhaka',
  Map<String, String> remote = const {},
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final overrides = await tester.runAsync(
    () => fixedDayOverrides(DateTime(2027, 2, 9), districtId: districtId),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...overrides!,
        compassServiceProvider.overrideWithValue(compass),
        remoteConfigSourceProvider.overrideWithValue(
          StaticRemoteConfigSource(remote),
        ),
      ],
      child: const MaterialApp(
        locale: Locale('bn'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: QiblaScreen(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('no compass: bearing, direction and how to use it', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('ঢাকা থেকে কিবলার দিক'), findsOneWidget);
    expect(find.text('২৭৮°'), findsOneWidget);
    expect(find.text('পশ্চিম'), findsOneWidget);
    expect(find.textContaining('ঘড়ির কাঁটার দিকে ২৭৮°'), findsOneWidget);
    expect(find.text('আপনি কিবলার দিকে আছেন'), findsNothing);
  });

  testWidgets('with a compass: facing, or which way to turn', (tester) async {
    await _pump(tester, compass: const _FixedCompass(276));
    expect(find.text('আপনি কিবলার দিকে আছেন'), findsOneWidget);
    expect(find.textContaining('ফোন সমতল রাখুন'), findsOneWidget);

    await _pump(tester, compass: const _FixedCompass(200));
    expect(find.text('ডান দিকে ঘুরুন'), findsOneWidget);
  });

  testWidgets('follows the chosen district', (tester) async {
    await _pump(tester, districtId: 'sylhet');
    expect(find.text('সিলেট থেকে কিবলার দিক'), findsOneWidget);
  });

  testWidgets('survives 200% text on a small phone', (tester) async {
    await _pump(tester, size: const Size(375, 667), textScale: 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switched off shows the off message', (tester) async {
    await _pump(
      tester,
      remote: {...AppFlags.defaultValues, FlagKeys.qibla: 'false'},
    );
    expect(find.text('এই ফিচার এখন বন্ধ আছে'), findsOneWidget);
  });
}
