import 'dart:io' show Platform;

import 'package:deensathi/core/platform/home_widget/home_widget_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';

HomeWidgetService createHomeWidgetService() => Platform.isAndroid
    ? const AndroidHomeWidgetService()
    : const NoHomeWidgetService();

/// Android, with home_widget. The widgets themselves are native
/// (`android/app/src/main/kotlin/.../widget/`).
class AndroidHomeWidgetService implements HomeWidgetService {
  const AndroidHomeWidgetService();

  /// Must match `PrayerWidgetProvider.DATA_KEY`.
  static const String _dataKey = 'prayer_widget';

  /// Full class names: the staging flavor's application ID differs from the
  /// Kotlin package.
  static const List<String> _providers = [
    'com.studio71.deensathi.widget.SmallPrayerWidget',
    'com.studio71.deensathi.widget.WidePrayerWidget',
    'com.studio71.deensathi.widget.SlimPrayerWidget',
  ];

  @override
  bool get isSupported => true;

  @override
  Future<void> update(String payload) async {
    try {
      await HomeWidget.saveWidgetData<String>(_dataKey, payload);
      for (final provider in _providers) {
        await HomeWidget.updateWidget(qualifiedAndroidName: provider);
      }
    } on PlatformException catch (e) {
      // The widget keeps its last data; the app itself must not suffer.
      debugPrint('Home widget update failed: ${e.code}');
    }
  }
}
