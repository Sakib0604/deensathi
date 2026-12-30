import 'package:deensathi/core/platform/crash/crash_reporter.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

CrashReporter createCrashReporter() => const FirebaseCrashReporter();

/// Android and iOS, with Firebase Crashlytics.
class FirebaseCrashReporter implements CrashReporter {
  const FirebaseCrashReporter();

  @override
  bool get isSupported => true;

  @override
  Future<void> setEnabled({required bool enabled}) => _quietly(() async {
    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(enabled);
    if (!enabled) await crashlytics.deleteUnsentReports();
  });

  @override
  Future<void> record(Object error, StackTrace? stack, {bool fatal = false}) =>
      _quietly(
        () => FirebaseCrashlytics.instance.recordError(
          error,
          stack,
          fatal: fatal,
          printDetails: false,
        ),
      );

  static Future<void> _quietly(Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (e) {
      debugPrint('Crash reporting failed: $e');
    }
  }
}
