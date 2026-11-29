import 'package:deensathi/app/router/app_shell.dart';
import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/features/duas/presentation/screens/duas_screen.dart';
import 'package:deensathi/features/home/presentation/screens/home_screen.dart';
import 'package:deensathi/features/khatm/presentation/screens/khatm_screen.dart';
import 'package:deensathi/features/more/presentation/screens/more_screen.dart';
import 'package:deensathi/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:deensathi/features/prayer_times/presentation/screens/timetable_screen.dart';
import 'package:deensathi/features/quran/presentation/screens/quran_screen.dart';
import 'package:deensathi/features/quran/presentation/screens/surah_reader_screen.dart';
import 'package:deensathi/features/tracker/presentation/screens/tracker_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Where to send the user, or null to stay: first-run users always see
/// onboarding; finished users never return to it.
String? onboardingRedirect({
  required bool hasOnboarded,
  required String location,
}) {
  final atWelcome = location == RoutePaths.welcome;
  if (!hasOnboarded && !atWelcome) return RoutePaths.welcome;
  if (hasOnboarded && atWelcome) return RoutePaths.home;
  return null;
}

final appRouterProvider = Provider<GoRouter>((ref) {
  // The router is built once; this notifier re-runs the redirect when
  // onboarding finishes, without rebuilding the router.
  final hasOnboarded = ValueNotifier<bool>(
    ref.read(appSettingsProvider).hasOnboarded,
  );
  ref.listen(
    appSettingsProvider.select((s) => s.hasOnboarded),
    (_, value) => hasOnboarded.value = value,
  );
  ref.onDispose(hasOnboarded.dispose);

  return GoRouter(
    initialLocation: RoutePaths.home,
    refreshListenable: hasOnboarded,
    redirect: (context, state) => onboardingRedirect(
      hasOnboarded: hasOnboarded.value,
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: RoutePaths.welcome,
        builder: (context, state) => const OnboardingScreen(),
      ),
      // Five tabs; each keeps its own navigation stack and scroll position.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.home,
                builder: (context, state) => const HomeScreen(),
              ),
              GoRoute(
                path: RoutePaths.timetable,
                builder: (context, state) => const TimetableScreen(),
              ),
              GoRoute(
                path: RoutePaths.khatm,
                builder: (context, state) => const KhatmScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.quran,
                builder: (context, state) => const QuranScreen(),
              ),
              GoRoute(
                path: RoutePaths.surahPattern,
                builder: (context, state) => SurahReaderScreen(
                  surahId:
                      int.tryParse(state.pathParameters['surah'] ?? '') ?? 1,
                  initialAyah:
                      int.tryParse(state.uri.queryParameters['ayah'] ?? '') ??
                      1,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.tracker,
                builder: (context, state) => const TrackerScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.duas,
                builder: (context, state) => const DuasScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.more,
                builder: (context, state) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
