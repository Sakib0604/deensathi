import 'package:deensathi/core/platform/crash/crash_reporter_stub.dart'
    if (dart.library.io) 'package:deensathi/core/platform/crash/crash_reporter_mobile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Platform interface for crash reports. Reports never carry a user name,
/// district, tracker or reading data: pass only the error itself.
abstract interface class CrashReporter {
  /// False on the web (Crashlytics has no web version).
  bool get isSupported;

  /// Turns sending on or off; remembered on the device, so it also holds
  /// while the app starts. Off deletes reports not sent yet (a crash while
  /// off is deleted on the next start).
  Future<void> setEnabled({required bool enabled});

  /// Never throws: a failing report must not cause another error.
  Future<void> record(Object error, StackTrace? stack, {bool fatal = false});
}

/// The web: errors only reach the browser console.
class NoCrashReporter implements CrashReporter {
  const NoCrashReporter();

  @override
  bool get isSupported => false;

  @override
  Future<void> setEnabled({required bool enabled}) async {}

  @override
  Future<void> record(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
  }) async {}
}

/// This platform's reporter. `bootstrap()` needs it before any provider
/// exists, to catch startup errors.
CrashReporter platformCrashReporter() => createCrashReporter();

final crashReporterProvider = Provider<CrashReporter>(
  (ref) => platformCrashReporter(),
);
