import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/features/khatm/presentation/screens/khatm_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

Future<InMemoryKhatmRepository> _pump(
  WidgetTester tester,
  DateTime now, {
  Map<String, String> remote = const {},
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = InMemoryKhatmRepository();
  final overrides = await tester.runAsync(
    () => fixedDayOverrides(now, khatm: repository),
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
        home: KhatmScreen(),
      ),
    ),
  );
  await tester.pump();
  return repository;
}

void main() {
  testWidgets('logs pages on a Ramadan day (iPhone SE)', (tester) async {
    final repository = await _pump(
      tester,
      DateTime(2027, 2, 9, 20),
      size: const Size(375, 667),
    );
    expect(find.text('আজকের লক্ষ্য · রোজা ১'), findsOneWidget);
    expect(find.text('/ ২১ পৃষ্ঠা'), findsOneWidget);
    expect(find.text('পারা ১, পৃষ্ঠা ১ থেকে পড়ুন'), findsOneWidget);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip('এক পৃষ্ঠা বাড়ান'));
      await tester.pump();
    }
    expect(find.text('৩'), findsOneWidget);
    expect(find.text('পারা ১, পৃষ্ঠা ৪ থেকে পড়ুন'), findsOneWidget);
    expect(repository.log, {DateTime(2027, 2, 9): 3});
    expect(find.text('পরিবার বা বন্ধুদের সাথে গ্রুপ খতম'), findsNothing);
  });

  testWidgets('before Ramadan shows the plan, no logging', (tester) async {
    await _pump(tester, DateTime(2026, 11, 29));
    expect(find.textContaining('প্রতিদিন ২১ পৃষ্ঠা পড়লে'), findsOneWidget);
    expect(find.byTooltip('এক পৃষ্ঠা বাড়ান'), findsNothing);
    expect(find.text('৩০ দিনের হিসাব'), findsOneWidget);
  });

  testWidgets('Group Khatm link appears only when switched on', (tester) async {
    await _pump(
      tester,
      DateTime(2027, 2, 9),
      remote: {...AppFlags.defaultValues, FlagKeys.groupKhatm: 'true'},
    );
    await tester.scrollUntilVisible(
      find.text('পরিবার বা বন্ধুদের সাথে গ্রুপ খতম'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('পরিবার বা বন্ধুদের সাথে গ্রুপ খতম'), findsOneWidget);
  });

  testWidgets('switched off: the deep link shows the off message', (
    tester,
  ) async {
    await _pump(
      tester,
      DateTime(2027, 2, 9),
      remote: {FlagKeys.khatmPlanner: 'false'},
    );
    expect(find.text('এই ফিচার এখন বন্ধ আছে'), findsOneWidget);
    // Sanity: the flag really is off.
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold)),
    );
    expect(container.read(featureFlagsProvider).khatmPlanner, isFalse);
  });
}
