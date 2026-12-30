import 'package:deensathi/core/platform/notification/notification_service.dart';

NotificationService createNotificationService() => WebNotificationService();

/// Web app: no reminders. Screens check [isSupported] and show the
/// "get the Android app" banner instead.
class WebNotificationService implements NotificationService {
  @override
  bool get isSupported => false;

  @override
  int get maxPending => 0;

  @override
  bool get needsBatteryHelp => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<bool> canScheduleExact() async => false;

  @override
  Future<bool> requestExactAlarms() async => false;

  @override
  Future<void> replaceAll(
    List<ScheduledReminder> reminders, {
    required ReminderChannelNames channels,
  }) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> prepareAnnouncements({required String channelName}) async {}

  @override
  Future<void> showAnnouncement({
    required int id,
    required String title,
    required String body,
    required String channelName,
    String? route,
  }) async {}

  @override
  Stream<String> get announcementTaps => const Stream.empty();

  @override
  Future<String?> launchAnnouncement() async => null;
}
