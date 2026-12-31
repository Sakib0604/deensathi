import 'package:deensathi/core/platform/web_app/web_app_stub.dart'
    if (dart.library.js_interop) 'package:deensathi/core/platform/web_app/web_app_web.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What somebody using the web app in a browser would be better off with.
enum InstallHint {
  /// Android: the real app, which has reminders.
  androidApp,

  /// iPhone and iPad: the web app on the home screen.
  homeScreen,
}

/// Null in the apps, on a computer, and on an iPhone's home screen.
final installHintProvider = Provider<InstallHint?>((ref) {
  if (!kIsWeb) return null;
  return switch (defaultTargetPlatform) {
    // Also when on the home screen: the app has reminders, this hasn't.
    TargetPlatform.android => InstallHint.androidApp,
    TargetPlatform.iOS when !isOnHomeScreen() => InstallHint.homeScreen,
    _ => null,
  };
});
