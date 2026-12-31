import 'package:deensathi/app/router/app_shell.dart';
import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/features/account/presentation/screens/account_screen.dart';
import 'package:deensathi/features/duas/presentation/screens/dua_detail_screen.dart';
import 'package:deensathi/features/duas/presentation/screens/duas_screen.dart';
import 'package:deensathi/features/group_khatm/presentation/screens/group_detail_screen.dart';
import 'package:deensathi/features/group_khatm/presentation/screens/group_form_screen.dart';
import 'package:deensathi/features/group_khatm/presentation/screens/group_join_screen.dart';
import 'package:deensathi/features/group_khatm/presentation/screens/group_list_screen.dart';
import 'package:deensathi/features/home/presentation/screens/home_screen.dart';
import 'package:deensathi/features/khatm/presentation/screens/khatm_screen.dart';
import 'package:deensathi/features/more/presentation/screens/more_screen.dart';
import 'package:deensathi/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:deensathi/features/prayer_times/data/prayer_times_providers.dart';
import 'package:deensathi/features/prayer_times/presentation/screens/timetable_screen.dart';
import 'package:deensathi/features/qibla/presentation/screens/qibla_screen.dart';
import 'package:deensathi/features/quran/presentation/controllers/quran_controllers.dart';
import 'package:deensathi/features/quran/presentation/screens/quran_screen.dart';
import 'package:deensathi/features/quran/presentation/screens/surah_reader_screen.dart';
import 'package:deensathi/features/settings/presentation/screens/battery_help_screen.dart';
import 'package:deensathi/features/settings/presentation/screens/install_guide_screen.dart';
import 'package:deensathi/features/settings/presentation/screens/location_settings_screen.dart';
import 'package:deensathi/features/settings/presentation/screens/prayer_settings_screen.dart';
import 'package:deensathi/features/settings/presentation/screens/settings_screen.dart';
import 'package:deensathi/features/settings/presentation/screens/sources_screen.dart';
import 'package:deensathi/features/tasbih/presentation/screens/tasbih_screen.dart';
import 'package:deensathi/features/tracker/presentation/screens/tracker_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Where to send the user, or null to stay: first-run users always see
/// onboarding; finished users never return to it. Afterwards they go to
/// [invite], the invite link they came with, or Home.
String? onboardingRedirect({
  required bool hasOnboarded,
  required String location,
  String? invite,
}) {
  final atWelcome = location == RoutePaths.welcome;
  if (!hasOnboarded && !atWelcome) return RoutePaths.welcome;
  if (hasOnboarded && atWelcome) return invite ?? RoutePaths.home;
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

  // Riverpod 3.3 pauses the listeners of screens hidden behind others and
  // resumes them while Flutter is building, which then schedules a rebuild
  // mid-frame (a debug assertion). Listening here — the router is never
  // paused — keeps the settings-dependent chain current instead.
  // TODO: drop once on flutter_riverpod >= 3.5 (needs Dart 3.12).
  ref.listen(prayerTimesRepositoryProvider, (_, _) {});

  String? invite;
  return GoRouter(
    initialLocation: RoutePaths.home,
    refreshListenable: hasOnboarded,
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (location.startsWith(RoutePaths.invitePrefix)) invite = location;
      return onboardingRedirect(
        hasOnboarded: hasOnboarded.value,
        location: location,
        invite: invite,
      );
    },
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
                path: RoutePaths.quranPagePattern,
                redirect: (context, state) async {
                  final page = int.tryParse(state.pathParameters['page'] ?? '');
                  final start = await ref.read(
                    quranPageStartProvider(page ?? 1).future,
                  );
                  return RoutePaths.surah(start.surah, ayah: start.ayah);
                },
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
              GoRoute(
                path: RoutePaths.duaPattern,
                builder: (context, state) =>
                    DuaDetailScreen(duaId: state.pathParameters['id'] ?? ''),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.more,
                builder: (context, state) => const MoreScreen(),
              ),
              GoRoute(
                path: RoutePaths.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
              GoRoute(
                path: RoutePaths.settingsLocation,
                builder: (context, state) => const LocationSettingsScreen(),
              ),
              GoRoute(
                path: RoutePaths.settingsPrayer,
                builder: (context, state) => const PrayerSettingsScreen(),
              ),
              GoRoute(
                path: RoutePaths.settingsAccount,
                builder: (context, state) => const AccountScreen(),
              ),
              GoRoute(
                path: RoutePaths.settingsBattery,
                builder: (context, state) => const BatteryHelpScreen(),
              ),
              GoRoute(
                path: RoutePaths.install,
                builder: (context, state) => const InstallGuideScreen(),
              ),
              GoRoute(
                path: RoutePaths.sources,
                builder: (context, state) => const SourcesScreen(),
              ),
              GoRoute(
                path: RoutePaths.tasbih,
                builder: (context, state) => const TasbihScreen(),
              ),
              GoRoute(
                path: RoutePaths.qibla,
                builder: (context, state) => const QiblaScreen(),
              ),
              GoRoute(
                path: RoutePaths.groups,
                builder: (context, state) => const GroupListScreen(),
              ),
              // Fixed paths come before the pattern that would match them.
              GoRoute(
                path: RoutePaths.groupNew,
                builder: (context, state) => const GroupFormScreen(),
              ),
              GoRoute(
                path: RoutePaths.groupJoin,
                builder: (context, state) => const GroupJoinScreen(),
              ),
              GoRoute(
                path: RoutePaths.invitePattern,
                builder: (context, state) =>
                    GroupJoinScreen(code: state.pathParameters['code']),
              ),
              GoRoute(
                path: RoutePaths.groupPattern,
                builder: (context, state) =>
                    GroupDetailScreen(groupId: state.pathParameters['id']!),
              ),
              GoRoute(
                path: RoutePaths.groupSettingsPattern,
                builder: (context, state) =>
                    GroupFormScreen(groupId: state.pathParameters['id']),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
