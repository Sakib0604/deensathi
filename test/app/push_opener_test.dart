import 'package:deensathi/app/router/app_router.dart';
import 'package:deensathi/app/router/push_opener.dart';
import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/platform/push/push_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/fakes.dart';

class _App extends ConsumerWidget {
  const _App();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(pushOpenerProvider);
    return MaterialApp.router(
      locale: const Locale('bn'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<GoRouter> _start(
  WidgetTester tester,
  FakePushService push,
  FakeNotificationService notifications,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final overrides = await tester.runAsync(
    () => fixedDayOverrides(
      DateTime(2026, 11, 29, 10),
      push: push,
      notifications: notifications,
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
  return ProviderScope.containerOf(
    tester.element(find.byType(Scaffold).first),
  ).read(appRouterProvider);
}

String _at(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.toString();

void main() {
  testWidgets('taps open the named screen, from background and foreground', (
    tester,
  ) async {
    final push = FakePushService();
    final notifications = FakeNotificationService();
    final router = await _start(tester, push, notifications);
    expect(_at(router), RoutePaths.home);

    push.openedController.add(
      const PushMessage(id: 'a', route: RoutePaths.tasbih),
    );
    await _settle(tester);
    expect(_at(router), RoutePaths.tasbih);

    notifications.taps.add(RoutePaths.timetable);
    await _settle(tester);
    expect(_at(router), RoutePaths.timetable);
  });

  testWidgets('a push that starts the app opens its screen', (tester) async {
    final router = await _start(
      tester,
      FakePushService(
        launch: const PushMessage(id: 'a', route: RoutePaths.qibla),
      ),
      FakeNotificationService(),
    );
    expect(_at(router), RoutePaths.qibla);
  });

  testWidgets('an announcement shown by the app can start it too', (
    tester,
  ) async {
    final router = await _start(
      tester,
      FakePushService(),
      FakeNotificationService()..launchRoute = RoutePaths.tasbih,
    );
    expect(_at(router), RoutePaths.tasbih);
  });

  testWidgets('only screens of this app are opened', (tester) async {
    final push = FakePushService();
    final router = await _start(tester, push, FakeNotificationService());
    for (final bad in [
      null,
      '',
      'tasbih',
      '/no-such-screen',
      'https://example.com/tasbih',
      '//example.com/tasbih',
    ]) {
      expect(pushDestination(router, bad), isNull, reason: '$bad');
    }
    expect(pushDestination(router, '/duas/iftar'), '/duas/iftar');

    push.openedController.add(
      const PushMessage(id: 'a', route: '/no-such-screen'),
    );
    await _settle(tester);
    expect(_at(router), RoutePaths.home);
  });
}
