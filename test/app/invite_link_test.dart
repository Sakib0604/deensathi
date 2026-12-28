import 'package:deensathi/app/router/app_router.dart';
import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  testWidgets('an invite link on first launch waits for onboarding', (
    tester,
  ) async {
    final overrides = await tester.runAsync(
      () => fixedDayOverrides(DateTime(2026, 11, 29, 10), hasOnboarded: false),
    );
    final container = ProviderContainer(
      overrides: [
        ...overrides!,
        ...quranOverrides(InMemoryQuranPrefsRepository()),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    String at() => router.routerDelegate.currentConfiguration.uri.toString();
    final link = '${RoutePaths.invitePrefix}${'A' * 22}';

    router.go(link);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          locale: const Locale('bn'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(at(), RoutePaths.welcome);

    await container
        .read(appSettingsProvider.notifier)
        .completeOnboarding(remindersEnabled: false);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(at(), link);
  });
}
