import 'dart:async';

import 'package:deensathi/app/router/app_router.dart';
import 'package:deensathi/core/platform/notification/notification_service.dart';
import 'package:deensathi/core/platform/push/push_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// [route] if it is a screen of this app, otherwise null (the app then just
/// opens). Messages are outside input: web addresses and unknown paths are
/// ignored.
String? pushDestination(GoRouter router, String? route) {
  if (route == null || !route.startsWith('/')) return null;
  final uri = Uri.tryParse(route);
  if (uri == null || uri.hasScheme || uri.hasAuthority) return null;
  return router.configuration.findMatch(uri).isError ? null : route;
}

/// Opens the screen a tapped announcement names, whether the app was open,
/// in the background or closed. Watched by the app root.
final pushOpenerProvider = Provider<void>((ref) {
  final push = ref.watch(pushServiceProvider);
  if (!push.isSupported) return;
  final notifications = ref.watch(notificationServiceProvider);
  final router = ref.watch(appRouterProvider);

  void open(String? route) {
    final destination = pushDestination(router, route);
    if (destination != null) router.go(destination);
  }

  final subscriptions = [
    push.opened.listen((m) => open(m.route)),
    notifications.announcementTaps.listen(open),
  ];
  unawaited(push.launchMessage().then((m) => open(m?.route)));
  unawaited(notifications.launchAnnouncement().then(open));
  ref.onDispose(() {
    for (final s in subscriptions) {
      s.cancel();
    }
  });
});
