import 'package:deensathi/app/router/app_router.dart';
import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/features/home/presentation/screens/home_screen.dart';
import 'package:deensathi/features/khatm/presentation/screens/khatm_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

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
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('"continue" opens the reader at the next page; back returns', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final overrides = await tester.runAsync(
      () => fixedDayOverrides(
        DateTime(2027, 2, 10, 10),
        khatm: InMemoryKhatmRepository({DateTime(2027, 2, 9): 21}),
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...overrides!,
          ...quranOverrides(InMemoryQuranPrefsRepository()),
        ],
        child: const _App(),
      ),
    );
    await _settle(tester);
    GoRouter.of(
      tester.element(find.byType(Scaffold).first),
    ).go(RoutePaths.khatm);
    await _settle(tester);

    await tester.tap(find.text('পারা ২, পৃষ্ঠা ২২ থেকে পড়ুন'));
    await _settle(tester);
    expect(find.text('আল-বাকারা'), findsOneWidget);
    expect(find.text('১৪২'), findsOneWidget);

    await tester.tap(find.byTooltip('পিছনে').last);
    await _settle(tester);
    expect(find.byType(KhatmScreen), findsOneWidget);

    // Khatm was opened directly, as after a browser refresh: nothing is
    // behind it, so back goes Home.
    await tester.tap(find.byTooltip('পিছনে').last);
    await _settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
