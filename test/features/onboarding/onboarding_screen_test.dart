import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/location/geo_point.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/core/platform/location/device_location_service.dart';
import 'package:deensathi/core/platform/notification/notification_service.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

class _App extends ConsumerWidget {
  const _App();

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
    locale: Locale(ref.watch(appSettingsProvider).languageCode),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: const OnboardingScreen(),
  );
}

void main() {
  testWidgets('walks through all three steps on a phone', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final settings = InMemorySettingsRepository();
    final districts = await tester.runAsync(loadBundledDistricts);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settings),
          notificationServiceProvider.overrideWithValue(
            FakeNotificationService(),
          ),
          districtsProvider.overrideWithValue(districts!),
          deviceLocationServiceProvider.overrideWithValue(
            FakeDeviceLocationService(const Ok(GeoPoint(22.82, 89.55))),
          ),
        ],
        child: const _App(),
      ),
    );
    await tester.pumpAndSettle();

    // Step 1: Bangla by default; switching to English changes the UI.
    expect(find.text('শুরু করুন'), findsOneWidget);
    expect(find.text('১/৩'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Get started'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    // Step 2: Next stays disabled until a district is chosen.
    expect(find.text('Choose your area'), findsOneWidget);
    final next = find.widgetWithText(TextButton, 'Next');
    expect(tester.widget<TextButton>(next).onPressed, isNull);
    // GPS finds Khulna; a manual search then picks Sylhet instead.
    await tester.tap(find.text('Use current location'));
    await tester.pumpAndSettle();
    expect(find.text('Your district: Khulna'), findsOneWidget);
    expect(tester.widget<TextButton>(next).onPressed, isNotNull);
    await tester.enterText(find.byType(TextFormField), 'syl');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sylhet'));
    await tester.pumpAndSettle();
    expect(find.text('Your district: Khulna'), findsNothing);
    await tester.tap(next);
    await tester.pumpAndSettle();

    // Step 3: reminders; "Not now" finishes onboarding.
    expect(find.text('Never miss Sehri or Iftar'), findsOneWidget);
    await tester.tap(find.text('Not now'));
    // In the app the router now leaves this screen; here the busy spinner
    // keeps animating, so pump once instead of waiting to settle.
    await tester.pump();
    expect(settings.saved.districtId, 'sylhet');
    expect(settings.saved.languageCode, 'en');
    expect(settings.saved.hasOnboarded, isTrue);
  });
}
