import 'package:deensathi/core/platform/notification/notification_service.dart';

NotificationService createNotificationService() => MobileNotificationService();

/// Android and iOS. Week 2: implement with flutter_local_notifications.
class MobileNotificationService implements NotificationService {
  @override
  bool get isSupported => true;

  @override
  Future<bool> requestPermission() async => false; // TODO(week2): real permission flow

  @override
  Future<void> scheduleReminder({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  }) async {
    // TODO(week2): schedule with flutter_local_notifications
  }

  @override
  Future<void> cancelAll() async {
    // TODO(week2)
  }
}
