import 'package:deensathi/core/platform/home_widget/home_widget_service_stub.dart'
    if (dart.library.io) 'package:deensathi/core/platform/home_widget/home_widget_service_mobile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Platform interface for the home-screen widgets. The rest of the app uses
/// this, never a plugin, so tests can fake it.
abstract interface class HomeWidgetService {
  /// Android only for now (iOS widgets come with the iOS release).
  bool get isSupported;

  /// Stores [payload] (JSON, read by `PrayerWidgetProvider.kt`) and redraws
  /// every widget on the home screen.
  Future<void> update(String payload);
}

/// The web and iOS: no widgets.
class NoHomeWidgetService implements HomeWidgetService {
  const NoHomeWidgetService();

  @override
  bool get isSupported => false;

  @override
  Future<void> update(String payload) async {}
}

/// Mobile: home_widget (behind a conditional import, because it uses
/// `dart:io`). Web: [NoHomeWidgetService].
final homeWidgetServiceProvider = Provider<HomeWidgetService>(
  (ref) => createHomeWidgetService(),
);
