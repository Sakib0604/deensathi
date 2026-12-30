import 'dart:io' show Platform;

import 'package:deensathi/core/platform/push/push_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

PushService createPushService() =>
    Platform.isAndroid ? const FirebasePushService() : const NoPushService();

/// Android, with Firebase Cloud Messaging. In the background Android shows
/// the notification itself (channel and icon are set in the manifest).
class FirebasePushService implements PushService {
  const FirebasePushService();

  @override
  bool get isSupported => true;

  @override
  Future<void> start() => FirebaseMessaging.instance.setAutoInitEnabled(true);

  @override
  Future<void> subscribe(String topic) =>
      FirebaseMessaging.instance.subscribeToTopic(topic);

  @override
  Future<void> unsubscribe(String topic) =>
      FirebaseMessaging.instance.unsubscribeFromTopic(topic);

  @override
  Stream<PushMessage> get received => FirebaseMessaging.onMessage.map(_message);

  @override
  Stream<PushMessage> get opened =>
      FirebaseMessaging.onMessageOpenedApp.map(_message);

  @override
  Future<PushMessage?> launchMessage() async {
    final message = await FirebaseMessaging.instance.getInitialMessage();
    return message == null ? null : _message(message);
  }

  static PushMessage _message(RemoteMessage m) => PushMessage(
    id: m.messageId ?? '${m.sentTime?.millisecondsSinceEpoch ?? 0}',
    title: m.notification?.title,
    body: m.notification?.body,
    route: switch (m.data[PushMessage.routeKey]) {
      final String route => route,
      _ => null,
    },
  );
}
