import 'package:deensathi/core/platform/notification/notification_service.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/features/prayer_times/data/prayer_times_providers.dart';
import 'package:deensathi/features/prayer_times/domain/entities/reminder_plan.dart';
import 'package:deensathi/features/prayer_times/presentation/controllers/reminder_scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  Future<(ProviderContainer, FakeNotificationService)> start(
    DateTime now, {
    bool enabled = true,
    bool supported = true,
    String language = 'bn',
    ReminderSettings settings = const ReminderSettings(),
  }) async {
    final service = FakeNotificationService(isSupported: supported);
    final c = ProviderContainer(
      overrides: [
        ...await fixedDayOverrides(
          now,
          language: language,
          notifications: service,
          remindersEnabled: enabled,
          reminders: InMemoryReminderSettingsRepository(settings),
        ),
        reminderNowProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(c.dispose);
    c.listen(reminderSyncProvider, (_, _) {});
    await c.read(reminderPlanProvider.future);
    await pumpEventQueue();
    return (c, service);
  }

  test('first day of Ramadan: Sehri and Iftar for the next days, in '
      'Bangla', () async {
    final (_, service) = await start(DateTime(2027, 2, 9));
    final first = service.scheduled.first;
    expect(first.title, 'সেহরির আর ৩০ মিনিট বাকি');
    expect(first.body, startsWith('সেহরি শেষ ভোর '));
    expect(first.body, endsWith(' · ঢাকা'));
    expect(first.channel, ReminderChannel.fasting);
    expect(service.scheduled[1].title, 'ইফতারের আর ১০ মিনিট বাকি');
    expect(service.scheduled, hasLength(2 * 10));
    expect(service.channels!.fasting, 'সেহরি ও ইফতার');
  });

  test('before Ramadan only prayer reminders can fire', () async {
    final (_, none) = await start(DateTime(2026, 11, 30));
    expect(none.scheduled, isEmpty);

    final (_, prayers) = await start(
      DateTime(2026, 11, 30),
      language: 'en',
      settings: const ReminderSettings(prayers: true),
    );
    expect(prayers.scheduled, hasLength(5 * 10));
    expect(prayers.scheduled.first.title, 'Time for Fajr');
    expect(prayers.scheduled.first.channel, ReminderChannel.prayer);
  });

  test('turned off or unsupported: nothing scheduled', () async {
    final (_, off) = await start(DateTime(2027, 2, 9), enabled: false);
    expect(off.scheduled, isEmpty);
    expect(off.replaceCalls, 1, reason: 'clears what was there');

    final (_, web) = await start(DateTime(2027, 2, 9), supported: false);
    expect(web.scheduled, isEmpty);
  });

  test('changing a switch re-plans', () async {
    final (c, service) = await start(DateTime(2027, 2, 9));
    await c
        .read(reminderSettingsProvider.notifier)
        .set(const ReminderSettings(iftar: false));
    await c.read(reminderPlanProvider.future);
    await pumpEventQueue();
    expect(service.scheduled, hasLength(10));
    expect(
      service.scheduled.every((r) => r.title.startsWith('সেহরির')),
      isTrue,
    );
    expect(c.read(appSettingsProvider).remindersEnabled, isTrue);
  });
}
