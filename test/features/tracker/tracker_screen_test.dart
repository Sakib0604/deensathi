import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_log.dart';
import 'package:deensathi/features/tracker/presentation/screens/tracker_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

Future<InMemoryTrackerRepository> _pump(
  WidgetTester tester,
  DateTime now, {
  Map<String, String> remote = const {},
  Size size = const Size(390, 844),
  double textScale = 1,
  String language = 'bn',
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final repository = InMemoryTrackerRepository();
  final overrides = await tester.runAsync(
    () => fixedDayOverrides(now, tracker: repository, language: language),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...overrides!,
        remoteConfigSourceProvider.overrideWithValue(
          StaticRemoteConfigSource(remote),
        ),
      ],
      child: MaterialApp(
        locale: Locale(language),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const TrackerScreen(),
      ),
    ),
  );
  await tester.pump();
  return repository;
}

void main() {
  testWidgets('ticks today\'s items (iPhone SE)', (tester) async {
    final semantics = tester.ensureSemantics();
    final repository = await _pump(
      tester,
      DateTime(2027, 2, 10, 21),
      size: const Size(375, 667),
    );
    expect(find.text('রোজা ২ · আজকের অগ্রগতি'), findsOneWidget);
    expect(find.text('০ / ৮ সম্পন্ন'), findsOneWidget);

    await tester.tap(find.text('রোজা').last);
    await tester.pump();
    await tester.tap(find.text('ফজর'));
    await tester.pump();
    expect(find.text('২ / ৮ সম্পন্ন'), findsOneWidget);
    expect(repository.log.itemsOn(DateTime(2027, 2, 10)), {
      TrackerItem.fast,
      TrackerItem.fajr,
    });
    expect(find.bySemanticsLabel(RegExp('টানা ১ দিন রোজা')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('an earlier day can be opened; a later one can\'t', (
    tester,
  ) async {
    await _pump(tester, DateTime(2027, 2, 10));
    await tester.tap(find.text('৩'));
    await tester.pump();
    expect(find.text('রোজা ২ · আজকের অগ্রগতি'), findsOneWidget);
    await tester.tap(find.text('১'));
    await tester.pump();
    expect(find.text('রোজা ১ · অগ্রগতি'), findsOneWidget);
  });

  testWidgets('before Ramadan explains when it starts', (tester) async {
    await _pump(tester, DateTime(2026, 11, 29), language: 'en');
    expect(find.textContaining('Ramadan starts on 9 February'), findsOneWidget);
    expect(find.text('Saved only on this phone'), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);
  });

  testWidgets('survives 200% text on a small phone', (tester) async {
    await _pump(
      tester,
      DateTime(2027, 2, 10),
      size: const Size(375, 667),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('switched off shows the off message', (tester) async {
    await _pump(
      tester,
      DateTime(2027, 2, 10),
      remote: {...AppFlags.defaultValues, FlagKeys.tracker: 'false'},
    );
    expect(find.text('এই ফিচার এখন বন্ধ আছে'), findsOneWidget);
  });
}
