import 'package:deensathi/core/platform/notification/notification_service_stub.dart'
    if (dart.library.io) 'package:deensathi/core/platform/notification/notification_service_mobile.dart'
    if (dart.library.js_interop) 'package:deensathi/core/platform/notification/notification_service_web.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Android notification channels (the user can mute each in system
/// settings). Sehri/Iftar are urgent; prayer times are normal.
enum ReminderChannel { fasting, prayer }

/// One scheduled notification, already worded in the user's language.
class ScheduledReminder {
  const ScheduledReminder({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
    required this.channel,
  });

  final int id;

  /// An absolute moment; the device's time zone doesn't matter.
  final DateTime at;
  final String title;
  final String body;
  final ReminderChannel channel;
}

/// Channel names shown in Android's notification settings.
class ReminderChannelNames {
  const ReminderChannelNames({required this.fasting, required this.prayer});

  final String fasting;
  final String prayer;
}

/// Platform interface. The rest of the app depends on this, never on a
/// specific plugin, so web and iOS can get their own version without changes
/// elsewhere. The same pattern is used for storage, compass and widgets.
abstract interface class NotificationService {
  /// False on web: reminders are Android/iOS only.
  bool get isSupported;

  /// Most reminders to keep scheduled at once (iOS allows 64).
  int get maxPending;

  /// Android: battery savers can block reminders, so Settings links to
  /// the help screen.
  bool get needsBatteryHelp;

  /// Asks to show notifications (Android 13+, iOS). True if allowed.
  Future<bool> requestPermission();

  /// Whether reminders can fire at the exact minute. Android 12+ needs the
  /// "Alarms & reminders" permission for that; without it they may come a
  /// few minutes late. Always true elsewhere.
  Future<bool> canScheduleExact();

  /// Opens the system page for the exact-alarm permission (Android 12+).
  Future<bool> requestExactAlarms();

  /// Cancels every scheduled reminder and schedules [reminders] instead.
  /// Notifications already showing stay.
  Future<void> replaceAll(
    List<ScheduledReminder> reminders, {
    required ReminderChannelNames channels,
  });

  Future<void> cancelAll();

  /// Creates (or renames) the channel push announcements use, which must
  /// exist before Android shows one while the app is closed.
  Future<void> prepareAnnouncements({required String channelName});

  /// Shows an announcement now; [route] comes back when it is tapped.
  Future<void> showAnnouncement({
    required int id,
    required String title,
    required String body,
    required String channelName,
    String? route,
  });

  /// Routes of announcements tapped while the app is running.
  Stream<String> get announcementTaps;

  /// The route of the announcement whose tap started the app, if any.
  Future<String?> launchAnnouncement();
}

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => createNotificationService(),
);
