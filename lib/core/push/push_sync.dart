import 'dart:async';
import 'dart:ui' show Locale;

import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/platform/notification/notification_service.dart';
import 'package:deensathi/core/platform/push/push_service.dart';
import 'package:deensathi/core/push/push_topic_syncer.dart';
import 'package:deensathi/core/push/push_topics.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _topicSyncerProvider = Provider<PushTopicSyncer>(
  (ref) => PushTopicSyncer(ref.watch(pushServiceProvider)),
);

String _channelName(String languageCode) =>
    lookupAppLocalizations(Locale(languageCode)).announcementChannel;

/// Keeps push topics and the notification channel in step with the
/// settings, and shows messages that arrive while the app is open. Watched
/// by the app root.
final pushSyncProvider = Provider<void>((ref) {
  final push = ref.watch(pushServiceProvider);
  if (!push.isSupported) return;
  final notifications = ref.watch(notificationServiceProvider);

  // All 64 bundled districts are in Bangladesh.
  ref.listen(
    appSettingsProvider.select(
      (s) => (s.hasOnboarded, s.districtId != null, s.languageCode),
    ),
    (_, next) {
      final (hasOnboarded, isInBangladesh, languageCode) = next;
      if (!hasOnboarded) return;
      unawaited(
        notifications.prepareAnnouncements(
          channelName: _channelName(languageCode),
        ),
      );
      unawaited(
        ref
            .read(_topicSyncerProvider)
            .sync(
              PushTopics.wanted(
                hasOnboarded: hasOnboarded,
                isInBangladesh: isInBangladesh,
                languageCode: languageCode,
              ),
            ),
      );
    },
    fireImmediately: true,
  );

  final received = push.received.listen((m) {
    final title = m.title;
    if (title == null) return; // data only: nothing to show
    unawaited(
      notifications.showAnnouncement(
        id: announcementId(m.id),
        title: title,
        body: m.body ?? '',
        route: m.route,
        channelName: _channelName(ref.read(appSettingsProvider).languageCode),
      ),
    );
  });
  ref.onDispose(received.cancel);
});

/// A notification id above every reminder id (those are built from dates,
/// below 2^30), so an announcement never replaces a reminder.
int announcementId(String messageId) =>
    0x40000000 | (messageId.hashCode & 0x3fffffff);
