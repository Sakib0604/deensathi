import 'package:deensathi/core/platform/crash/crash_reporter.dart';
import 'package:deensathi/core/platform/crash/crash_reporting.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

ProviderContainer _container(
  FakeCrashReporter reporter, {
  bool allowed = true,
}) {
  final container = ProviderContainer(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(
        InMemorySettingsRepository(),
      ),
      crashReporterProvider.overrideWithValue(reporter),
      crashReportingAllowedProvider.overrideWithValue(allowed),
    ],
  );
  addTearDown(container.dispose);
  container.listen(crashReportingSyncProvider, (_, _) {});
  return container;
}

void main() {
  test('on by default; follows the switch', () async {
    final reporter = FakeCrashReporter();
    final container = _container(reporter);
    expect(reporter.enabled, [true]);
    final settings = container.read(appSettingsProvider.notifier);
    await settings.setCrashReports(enabled: false);
    await container.pump();
    await settings.setLanguage('en'); // unrelated change
    await container.pump();
    expect(reporter.enabled, [true, false]);
  });

  test('never on where the build may not send', () {
    final reporter = FakeCrashReporter();
    _container(reporter, allowed: false);
    expect(reporter.enabled, [false]);
  });

  test('unsupported platform: left alone', () {
    final reporter = FakeCrashReporter(isSupported: false);
    _container(reporter);
    expect(reporter.enabled, isEmpty);
  });

  test('uncaught errors are reported and still printed', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    final reporter = FakeCrashReporter();
    final oldFlutter = FlutterError.onError;
    final oldPlatform = PlatformDispatcher.instance.onError;
    final oldPresent = FlutterError.presentError;
    final printed = <Object>[];
    FlutterError.presentError = (d) => printed.add(d.exception);
    final bool handled;
    try {
      installCrashHandlers(reporter);
      FlutterError.onError!(const FlutterErrorDetails(exception: 'build'));
      FlutterError.onError!(
        const FlutterErrorDetails(exception: 'quiet', silent: true),
      );
      handled = PlatformDispatcher.instance.onError!('async', StackTrace.empty);
    } finally {
      FlutterError.onError = oldFlutter;
      PlatformDispatcher.instance.onError = oldPlatform;
      FlutterError.presentError = oldPresent;
    }
    expect(reporter.records, [
      (error: 'build', fatal: false),
      (error: 'async', fatal: true),
    ]);
    expect(printed, ['build', 'quiet']);
    expect(handled, isFalse, reason: 'Flutter still prints it');
  });
}
