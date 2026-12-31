import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the app is running, for "install the app" prompts. Only the web
/// app can be on a phone's browser; the installed app is always [app].
enum InstallPlatform { app, androidBrowser, iphoneBrowser, desktopBrowser }

/// On the web Flutter reads the platform from the browser's user agent, so
/// no plugin is needed.
InstallPlatform detectInstallPlatform({
  bool isWeb = kIsWeb,
  TargetPlatform? platform,
}) {
  if (!isWeb) return InstallPlatform.app;
  return switch (platform ?? defaultTargetPlatform) {
    TargetPlatform.android => InstallPlatform.androidBrowser,
    TargetPlatform.iOS => InstallPlatform.iphoneBrowser,
    _ => InstallPlatform.desktopBrowser,
  };
}

final installPlatformProvider = Provider<InstallPlatform>(
  (ref) => detectInstallPlatform(),
);
