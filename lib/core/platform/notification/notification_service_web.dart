import 'package:deensathi/core/platform/notification/notification_service.dart';

NotificationService createNotificationService() => WebNotificationService();

/// Web app: no reminders. Screens check [isSupported] and show the
/// "get the Android app" banner instead.
class WebNotificationService implements NotificationService {
  @override
  bool get isSupported => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> scheduleReminder({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> cancelAll() async {}
}
