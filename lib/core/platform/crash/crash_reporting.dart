import 'dart:async';

import 'package:deensathi/app/config/app_config.dart';
import 'package:deensathi/core/platform/crash/crash_reporter.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Sends every uncaught error to [reporter]; they still reach the console.
void installCrashHandlers(CrashReporter reporter) {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    if (details.silent) return;
    unawaited(reporter.record(details.exception, details.stack));
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(reporter.record(error, stack, fatal: true));
    return false; // not handled: Flutter prints it as usual
  };
}

/// Debug builds of the real app would fill its reports with half-finished
/// code; staging sends from debug builds too, so reporting can be tested.
final crashReportingAllowedProvider = Provider<bool>(
  (ref) => !(ref.watch(appConfigProvider).isProd && kDebugMode),
);

/// Keeps crash reporting equal to the switch in Settings. Watched by the
/// app root.
final crashReportingSyncProvider = Provider<void>((ref) {
  final chosen = ref.watch(appSettingsProvider.select((s) => s.crashReports));
  final reporter = ref.watch(crashReporterProvider);
  if (!reporter.isSupported) return;
  final allowed = ref.watch(crashReportingAllowedProvider);
  unawaited(reporter.setEnabled(enabled: chosen && allowed));
});
