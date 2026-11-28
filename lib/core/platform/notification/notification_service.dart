import 'package:deensathi/core/platform/notification/notification_service_stub.dart'
    if (dart.library.io) 'package:deensathi/core/platform/notification/notification_service_mobile.dart'
    if (dart.library.js_interop) 'package:deensathi/core/platform/notification/notification_service_web.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Platform interface. The rest of the app depends on this, never on a
/// specific plugin, so web and iOS can get their own version without changes
/// elsewhere. The same pattern is used for storage, compass and widgets.
abstract interface class NotificationService {
  /// False on web: reminders are Android/iOS only.
  bool get isSupported;

  Future<bool> requestPermission();

  Future<void> scheduleReminder({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  });

  Future<void> cancelAll();
}

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => createNotificationService(),
);
