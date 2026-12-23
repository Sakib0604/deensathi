import 'dart:io' show Platform;

import 'package:deensathi/core/platform/notification/notification_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

NotificationService createNotificationService() => MobileNotificationService();

/// Android and iOS, with flutter_local_notifications. Reminders are
/// scheduled in UTC: they are absolute moments, so no time-zone database
/// is needed. The plugin restores them after a reboot (boot receiver in the
/// Android manifest).
class MobileNotificationService implements NotificationService {
  MobileNotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _ready;

  static const String _fastingChannel = 'fasting_reminders';
  static const String _prayerChannel = 'prayer_reminders';
  static const String _icon = '@mipmap/ic_launcher';

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  Future<void> _init() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings(_icon),
      // Permission is asked from the onboarding/settings flow, not here.
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
  );

  @override
  bool get isSupported => true;

  @override
  int get maxPending => Platform.isIOS ? 60 : 300;

  @override
  bool get needsBatteryHelp => Platform.isAndroid;

  @override
  Future<bool> requestPermission() async {
    await _init();
    if (Platform.isAndroid) {
      return await _android?.requestNotificationsPermission() ?? false;
    }
    return await _ios?.requestPermissions(
          alert: true,
          badge: false,
          sound: true,
        ) ??
        false;
  }

  @override
  Future<bool> canScheduleExact() async {
    if (!Platform.isAndroid) return true;
    await _init();
    return await _android?.canScheduleExactNotifications() ?? false;
  }

  @override
  Future<bool> requestExactAlarms() async {
    if (!Platform.isAndroid) return true;
    await _init();
    return await _android?.requestExactAlarmsPermission() ?? false;
  }

  @override
  Future<void> replaceAll(
    List<ScheduledReminder> reminders, {
    required ReminderChannelNames channels,
  }) async {
    await _init();
    await _plugin.cancelAll();
    if (reminders.isEmpty) return;
    final mode = await canScheduleExact()
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    for (final r in reminders.take(maxPending)) {
      await _plugin.zonedSchedule(
        id: r.id,
        title: r.title,
        body: r.body,
        scheduledDate: tz.TZDateTime.from(r.at.toUtc(), tz.UTC),
        notificationDetails: _details(r.channel, channels),
        androidScheduleMode: mode,
      );
    }
  }

  @override
  Future<void> cancelAll() async {
    await _init();
    await _plugin.cancelAll();
  }

  static NotificationDetails _details(
    ReminderChannel channel,
    ReminderChannelNames names,
  ) {
    final fasting = channel == ReminderChannel.fasting;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        fasting ? _fastingChannel : _prayerChannel,
        fasting ? names.fasting : names.prayer,
        importance: fasting ? Importance.high : Importance.defaultImportance,
        priority: fasting ? Priority.high : Priority.defaultPriority,
        category: AndroidNotificationCategory.reminder,
      ),
      iOS: const DarwinNotificationDetails(presentSound: true),
    );
  }
}
