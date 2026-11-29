import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/location/geo_point.dart';
import 'package:deensathi/core/location/location_issue.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/core/platform/location/device_location_service.dart';
import 'package:deensathi/core/platform/notification/notification_service.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/features/onboarding/presentation/controllers/onboarding_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  late InMemorySettingsRepository settings;
  late FakeDeviceLocationService gps;

  Future<ProviderContainer> containerWith(
    FakeNotificationService notifications, {
    Result<GeoPoint> position = const Ok(GeoPoint(24.90, 91.87)),
  }) async {
    settings = InMemorySettingsRepository();
    gps = FakeDeviceLocationService(position);
    final container = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(settings),
        notificationServiceProvider.overrideWithValue(notifications),
        deviceLocationServiceProvider.overrideWithValue(gps),
        districtsProvider.overrideWithValue(await loadBundledDistricts()),
      ],
    );
    addTearDown(container.dispose);
    // Keep the auto-dispose controller alive for the whole test.
    container.listen(onboardingControllerProvider, (_, _) {});
    return container;
  }

  OnboardingController controllerOf(ProviderContainer c) =>
      c.read(onboardingControllerProvider.notifier);
  OnboardingState stateOf(ProviderContainer c) =>
      c.read(onboardingControllerProvider);

  test('phones get three steps, web gets two', () async {
    final phone = await containerWith(FakeNotificationService());
    expect(stateOf(phone).stepCount, 3);
    final web = await containerWith(
      FakeNotificationService(isSupported: false),
    );
    expect(stateOf(web).stepCount, 2);
  });

  test('choosing a language switches the app language', () async {
    final c = await containerWith(FakeNotificationService());
    await controllerOf(c).chooseLanguage('en');
    expect(c.read(appSettingsProvider).languageCode, 'en');
  });

  test('location step needs a district before moving on', () async {
    final c = await containerWith(FakeNotificationService());
    controllerOf(c).next();
    expect(stateOf(c).step, OnboardingStep.location);
    expect(stateOf(c).canLeaveLocation, isFalse);

    controllerOf(c).next();
    await Future<void>.delayed(Duration.zero);
    expect(stateOf(c).step, OnboardingStep.location);
    expect(settings.saved.districtId, isNull);
  });

  test('search filters the district list', () async {
    final c = await containerWith(FakeNotificationService());
    controllerOf(c).search('রাজ');
    final ids = c.read(onboardingDistrictsProvider).map((d) => d.id);
    expect(ids, containsAll(['rajshahi', 'rajbari']));
    expect(ids, isNot(contains('dhaka')));
  });

  test('full flow saves district, permission result and finishes', () async {
    final notifications = FakeNotificationService(grants: true);
    final c = await containerWith(notifications);
    controllerOf(c)
      ..next()
      ..chooseDistrict('sylhet');
    await controllerOf(c).confirmLocation();
    expect(stateOf(c).step, OnboardingStep.reminders);
    expect(settings.saved.districtId, 'sylhet');

    await controllerOf(c).enableReminders();
    expect(notifications.permissionRequests, 1);
    expect(settings.saved.hasOnboarded, isTrue);
    expect(settings.saved.remindersEnabled, isTrue);
  });

  test('denied permission still finishes, with reminders off', () async {
    final c = await containerWith(FakeNotificationService(grants: false));
    controllerOf(c).chooseDistrict('dhaka');
    await controllerOf(c).confirmLocation();
    await controllerOf(c).enableReminders();
    expect(settings.saved.hasOnboarded, isTrue);
    expect(settings.saved.remindersEnabled, isFalse);
  });

  test('"Not now" finishes without asking for permission', () async {
    final notifications = FakeNotificationService();
    final c = await containerWith(notifications);
    controllerOf(c).chooseDistrict('dhaka');
    await controllerOf(c).confirmLocation();
    await controllerOf(c).skipReminders();
    expect(notifications.permissionRequests, 0);
    expect(settings.saved.hasOnboarded, isTrue);
  });

  test('on web, confirming the location finishes onboarding', () async {
    final c = await containerWith(FakeNotificationService(isSupported: false));
    controllerOf(c).chooseDistrict('khulna');
    await controllerOf(c).confirmLocation();
    expect(settings.saved.hasOnboarded, isTrue);
    expect(settings.saved.districtId, 'khulna');
  });

  test('back returns to the previous step and stops at the first', () async {
    final c = await containerWith(FakeNotificationService());
    controllerOf(c)
      ..next()
      ..back();
    expect(stateOf(c).step, OnboardingStep.language);
    expect(stateOf(c).canGoBack, isFalse);
    controllerOf(c).back();
    expect(stateOf(c).step, OnboardingStep.language);
  });

  group('use current location', () {
    test('selects the nearest district and confirms it', () async {
      final c = await containerWith(FakeNotificationService());
      await controllerOf(c).useCurrentLocation();
      expect(stateOf(c).districtId, 'sylhet');
      expect(stateOf(c).canLeaveLocation, isTrue);
      expect(c.read(onboardingLocatedDistrictProvider)?.id, 'sylhet');
      expect(stateOf(c).locationIssue, isNull);
      expect(stateOf(c).isLocating, isFalse);
    });

    test('a manual pick afterwards hides the GPS confirmation', () async {
      final c = await containerWith(FakeNotificationService());
      await controllerOf(c).useCurrentLocation();
      controllerOf(c).chooseDistrict('dhaka');
      expect(c.read(onboardingLocatedDistrictProvider), isNull);
    });

    test('maps each failure to a reason and keeps the choice', () async {
      final cases = {
        FailureType.locationPermissionDenied: LocationIssue.permissionDenied,
        FailureType.locationServiceDisabled: LocationIssue.serviceDisabled,
        FailureType.timeout: LocationIssue.failed,
        FailureType.unknown: LocationIssue.failed,
      };
      for (final entry in cases.entries) {
        final c = await containerWith(
          FakeNotificationService(),
          position: Err(AppFailure(entry.key)),
        );
        controllerOf(c).chooseDistrict('khulna');
        await controllerOf(c).useCurrentLocation();
        expect(stateOf(c).locationIssue, entry.value, reason: '${entry.key}');
        expect(stateOf(c).districtId, 'khulna');
      }
    });

    test('outside Bangladesh selects nothing', () async {
      final c = await containerWith(
        FakeNotificationService(),
        position: const Ok(GeoPoint(51.51, -0.13)),
      );
      await controllerOf(c).useCurrentLocation();
      expect(stateOf(c).locationIssue, LocationIssue.outsideBangladesh);
      expect(stateOf(c).districtId, isNull);
    });

    test('a later success clears an earlier problem', () async {
      final c = await containerWith(
        FakeNotificationService(),
        position: const Err(AppFailure(FailureType.timeout)),
      );
      await controllerOf(c).useCurrentLocation();
      expect(stateOf(c).locationIssue, LocationIssue.failed);
      gps.result = const Ok(GeoPoint(23.78, 90.40));
      await controllerOf(c).useCurrentLocation();
      expect(stateOf(c).locationIssue, isNull);
      expect(stateOf(c).districtId, 'dhaka');
    });
  });
}
