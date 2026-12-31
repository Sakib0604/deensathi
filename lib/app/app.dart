import 'package:deensathi/app/router/app_router.dart';
import 'package:deensathi/app/router/push_opener.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/platform/crash/crash_reporting.dart';
import 'package:deensathi/core/push/push_sync.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/core/theme/app_theme.dart';
import 'package:deensathi/features/prayer_times/presentation/controllers/home_widget_sync.dart';
import 'package:deensathi/features/prayer_times/presentation/controllers/reminder_scheduler.dart';
import 'package:deensathi/features/tracker/presentation/controllers/tracker_sync_runner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeenSathiApp extends ConsumerWidget {
  const DeenSathiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keeps the phone's scheduled reminders in step (Android/iOS only).
    ref.watch(reminderSyncProvider);
    // Keeps the Android home-screen widgets in step.
    ref.watch(homeWidgetSyncProvider);
    ref.watch(crashReportingSyncProvider);
    // Push topics, messages while the app is open, and taps (Android only).
    ref.watch(pushSyncProvider);
    ref.watch(pushOpenerProvider);
    // Only for people who switched tracker sync on.
    ref.watch(trackerSyncRunnerProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: ref.watch(appRouterProvider),
      locale: Locale(
        ref.watch(appSettingsProvider.select((s) => s.languageCode)),
      ),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    );
  }
}
