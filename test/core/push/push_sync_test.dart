import 'dart:async';

import 'package:deensathi/core/platform/notification/notification_service.dart';
import 'package:deensathi/core/platform/push/push_service.dart';
import 'package:deensathi/core/push/push_sync.dart';
import 'package:deensathi/core/push/push_topic_syncer.dart';
import 'package:deensathi/core/push/push_topics.dart';
import 'package:deensathi/core/settings/app_settings.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/features/prayer_times/domain/entities/reminder_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

const _onboarded = AppSettings(districtId: 'dhaka', hasOnboarded: true);

ProviderContainer _container(
  FakePushService push,
  FakeNotificationService notifications,
  AppSettings settings,
) {
  final container = ProviderContainer(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(
        InMemorySettingsRepository(settings),
      ),
      pushServiceProvider.overrideWithValue(push),
      notificationServiceProvider.overrideWithValue(notifications),
    ],
  );
  addTearDown(container.dispose);
  container.listen(pushSyncProvider, (_, _) {});
  return container;
}

void main() {
  group('PushTopics.wanted', () {
    Set<String> wanted({
      bool onboarded = true,
      bool bd = true,
      String lang = 'bn',
    }) => PushTopics.wanted(
      hasOnboarded: onboarded,
      isInBangladesh: bd,
      languageCode: lang,
    );

    test('country and one language', () {
      expect(wanted(), {'bd', 'lang-bn'});
      expect(wanted(lang: 'en'), {'bd', 'lang-en'});
      expect(wanted(bd: false), {'lang-bn'});
    });

    test('nothing before onboarding is finished', () {
      expect(wanted(onboarded: false), isEmpty);
    });
  });

  group('PushTopicSyncer', () {
    test('a change while busy ends on the newest choice', () async {
      final push = FakePushService()..gate = Completer<void>();
      final syncer = PushTopicSyncer(push);
      final first = syncer.sync({'bd', 'lang-bn'});
      final second = syncer.sync({'bd', 'lang-en'});
      push.gate!.complete();
      await Future.wait([first, second]);
      expect(push.topics, {'bd', 'lang-en'});
    });

    test('a failure is quiet and the next sync tries again', () async {
      final push = FakePushService()..failing = true;
      final syncer = PushTopicSyncer(push);
      const wanted = {'bd', 'lang-bn'};
      await syncer.sync(wanted);
      expect(push.topics, isEmpty);
      push.failing = false;
      await syncer.sync(wanted);
      expect(push.topics, wanted);
    });
  });

  group('pushSyncProvider', () {
    test('registers only once onboarding is finished', () async {
      final push = FakePushService();
      final notifications = FakeNotificationService();
      final container = _container(push, notifications, const AppSettings());
      await pumpEventQueue();
      expect(push.calls, isEmpty);
      expect(notifications.announcementChannels, isEmpty);

      final settings = container.read(appSettingsProvider.notifier);
      await settings.setDistrict('sylhet');
      await settings.completeOnboarding(remindersEnabled: false);
      await pumpEventQueue();
      expect(push.calls.first, 'start');
      expect(push.topics, {'bd', 'lang-bn'});
    });

    test('a language change moves the topic and renames the channel', () async {
      final push = FakePushService();
      final notifications = FakeNotificationService();
      final container = _container(push, notifications, _onboarded);
      await pumpEventQueue();
      await container.read(appSettingsProvider.notifier).setLanguage('en');
      await pumpEventQueue();
      expect(push.topics, {'bd', 'lang-en'});
      expect(notifications.announcementChannels, ['ঘোষণা', 'Announcements']);
    });

    test('changing district tells the server nothing', () async {
      final push = FakePushService();
      final container = _container(push, FakeNotificationService(), _onboarded);
      await pumpEventQueue();
      push.calls.clear();
      await container.read(appSettingsProvider.notifier).setDistrict('khulna');
      await pumpEventQueue();
      expect(push.calls, isEmpty);
    });

    test('shows messages while the app is open, not data-only ones', () async {
      final push = FakePushService();
      final notifications = FakeNotificationService();
      _container(push, notifications, _onboarded);
      push.receivedController
        ..add(const PushMessage(id: 'a', title: 'T', body: 'B', route: '/duas'))
        ..add(const PushMessage(id: 'b'));
      await pumpEventQueue();
      expect(notifications.shown, [
        (id: announcementId('a'), title: 'T', body: 'B', route: '/duas'),
      ]);
    });

    test('unsupported: does nothing', () async {
      final push = FakePushService(isSupported: false);
      _container(push, FakeNotificationService(), _onboarded);
      await pumpEventQueue();
      expect(push.calls, isEmpty);
    });
  });

  test('announcement ids stay clear of reminder ids', () {
    final lastReminder = ReminderPlanner.idFor(DateTime(2099, 12, 31), 9);
    for (final id in ['', 'a', '0:1700000000%abc']) {
      expect(announcementId(id), greaterThan(lastReminder));
      expect(announcementId(id), lessThan(1 << 31), reason: 'Android int');
    }
  });
}
