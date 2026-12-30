import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/features/tasbih/domain/entities/tasbih_state.dart';
import 'package:deensathi/features/tasbih/presentation/screens/tasbih_screen.dart';
import 'package:deensathi/features/tasbih/presentation/widgets/tasbih_counter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

Future<InMemoryTasbihRepository> _pump(
  WidgetTester tester, {
  Map<String, String> remote = const {},
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final repo = InMemoryTasbihRepository();
  final overrides = await tester.runAsync(
    () => fixedDayOverrides(DateTime(2027, 2, 9, 21), tasbih: repo),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...overrides!,
        remoteConfigSourceProvider.overrideWithValue(
          StaticRemoteConfigSource(remote),
        ),
      ],
      child: const MaterialApp(
        locale: Locale('bn'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: TasbihScreen(),
      ),
    ),
  );
  await tester.pump();
  return repo;
}

void main() {
  testWidgets('taps count with a light vibration, up to "done"', (
    tester,
  ) async {
    final haptics = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final repo = await _pump(tester, size: const Size(375, 667));
    expect(find.text('/ ৩৩'), findsOneWidget);
    for (var i = 0; i < 33; i++) {
      await tester.tap(find.byType(TasbihCounter));
    }
    await tester.pump();
    expect(find.text('৩৩'), findsOneWidget);
    expect(find.text('সম্পন্ন'), findsOneWidget);
    expect(find.text('৩৩ বার'), findsOneWidget);
    expect(haptics, hasLength(33));
    expect(haptics.first, 'HapticFeedbackType.lightImpact');
    expect(repo.state!.countOf(Dhikr.subhanallah), 33);
  });

  testWidgets('switching dhikr and reset', (tester) async {
    final repo = await _pump(tester);
    await tester.tap(find.byType(TasbihCounter));
    await tester.tap(find.text('আল্লাহু আকবার'));
    await tester.pump();
    expect(find.text('আল্লাহ সবচেয়ে মহান'), findsOneWidget);
    expect(find.text('০'), findsOneWidget);
    await tester.tap(find.byType(TasbihCounter));
    await tester.tap(find.byType(TasbihCounter));
    await tester.pump();
    await tester.tap(find.byTooltip('শূন্য থেকে শুরু'));
    await tester.pump();
    expect(find.text('০'), findsOneWidget);
    expect(find.text('৩ বার'), findsOneWidget);
    expect(repo.state!.countOf(Dhikr.subhanallah), 1);
  });

  testWidgets('survives 200% text on a small phone', (tester) async {
    await _pump(tester, size: const Size(375, 667), textScale: 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switched off shows the off message', (tester) async {
    await _pump(
      tester,
      remote: {...AppFlags.defaultValues, FlagKeys.tasbih: 'false'},
    );
    expect(find.text('এই ফিচার এখন বন্ধ আছে'), findsOneWidget);
  });
}
