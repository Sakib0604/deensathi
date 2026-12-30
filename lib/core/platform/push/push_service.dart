import 'package:deensathi/core/platform/push/push_service_stub.dart'
    if (dart.library.io) 'package:deensathi/core/platform/push/push_service_mobile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A push message, as much of it as the app uses.
class PushMessage {
  const PushMessage({required this.id, this.title, this.body, this.route});

  /// Key of the message data that names the screen to open, e.g.
  /// `route: /timetable`.
  static const String routeKey = 'route';

  final String id;
  final String? title;
  final String? body;

  /// The screen to open on tap; checked before use.
  final String? route;
}

/// Platform interface for push messages. Messages go to topics only; the
/// app never sends the phone's token anywhere.
abstract interface class PushService {
  /// Android only for now: web push is after Eid, iOS comes with its release.
  bool get isSupported;

  /// Registers this phone for push. Nothing is registered before this.
  Future<void> start();

  Future<void> subscribe(String topic);
  Future<void> unsubscribe(String topic);

  /// Messages that arrive while the app is open (Android shows none itself).
  Stream<PushMessage> get received;

  /// Messages tapped while the app was in the background.
  Stream<PushMessage> get opened;

  /// The message whose tap started the app, if any (once per launch).
  Future<PushMessage?> launchMessage();
}

class NoPushService implements PushService {
  const NoPushService();

  @override
  bool get isSupported => false;

  @override
  Future<void> start() async {}

  @override
  Future<void> subscribe(String topic) async {}

  @override
  Future<void> unsubscribe(String topic) async {}

  @override
  Stream<PushMessage> get received => const Stream.empty();

  @override
  Stream<PushMessage> get opened => const Stream.empty();

  @override
  Future<PushMessage?> launchMessage() async => null;
}

final pushServiceProvider = Provider<PushService>((ref) => createPushService());
