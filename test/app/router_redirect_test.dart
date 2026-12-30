import 'package:deensathi/app/router/app_router.dart';
import 'package:deensathi/app/router/route_paths.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('first-run users are sent to onboarding from anywhere', () {
    for (final path in [RoutePaths.home, RoutePaths.quran, '/join/abc']) {
      expect(
        onboardingRedirect(hasOnboarded: false, location: path),
        RoutePaths.welcome,
      );
    }
    expect(
      onboardingRedirect(hasOnboarded: false, location: RoutePaths.welcome),
      isNull,
    );
  });

  test('onboarded users stay put and never see onboarding again', () {
    expect(
      onboardingRedirect(hasOnboarded: true, location: RoutePaths.quran),
      isNull,
    );
    expect(
      onboardingRedirect(hasOnboarded: true, location: RoutePaths.welcome),
      RoutePaths.home,
    );
    expect(
      onboardingRedirect(
        hasOnboarded: true,
        location: RoutePaths.welcome,
        invite: '/join/abc',
      ),
      '/join/abc',
    );
  });
}
