import 'package:deensathi/app/router/app_router.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

class _App extends ConsumerWidget {
  const _App(this.locale);

  final Locale locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    routerConfig: ref.watch(appRouterProvider),
  );
}

Future<void> _pump(
  WidgetTester tester,
  DateTime now,
  String language, {
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final overrides = await tester.runAsync(
    () => fixedDayOverrides(now, language: language),
  );
  await tester.pumpWidget(
    ProviderScope(overrides: overrides!, child: _App(Locale(language))),
  );
  // The clock stream never closes, so pump a few frames instead of settling.
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('Ramadan Home, then the timetable (Bangla, phone)', (
    tester,
  ) async {
    await _pump(tester, DateTime(2027, 2, 9, 15), 'bn');

    expect(find.text('১ রমজান ১৪৪৮'), findsOneWidget);
    expect(find.text('ইফতারের বাকি'), findsOneWidget);
    expect(find.text('ঢাকা'), findsOneWidget);
    expect(find.text('পরবর্তী'), findsOneWidget); // Asr pill

    await tester.tap(find.text('পুরো সময়সূচি'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('রমজান সময়সূচি ১৪৪৮'), findsOneWidget);
    expect(find.text('ঢাকা জেলা'), findsOneWidget);
    expect(find.text('রহমত'), findsOneWidget);

    await tester.tap(find.text('নাজাত'));
    await tester.pump();
    expect(find.text('৩০'), findsOneWidget);
  });

  testWidgets('outside Ramadan the hero shows the next prayer (English, SE)', (
    tester,
  ) async {
    await _pump(
      tester,
      DateTime(2026, 11, 29, 22),
      'en',
      size: const Size(375, 667),
    );
    expect(find.text('Next prayer: Fajr'), findsOneWidget);
    expect(find.text('17 Jumada al-Akhirah 1448'), findsOneWidget);
  });
}
