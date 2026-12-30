import 'package:deensathi/core/platform/notification/notification_service.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/features/prayer_times/data/prayer_times_providers.dart';
import 'package:deensathi/features/prayer_times/domain/entities/reminder_plan.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether reminders can fire at the exact minute (Android 12+ permission).
final exactAlarmAllowedProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(notificationServiceProvider).canScheduleExact(),
);

/// What a switch shows: on only when reminders are allowed and chosen.
final effectiveReminderSettingsProvider = Provider<ReminderSettings>((ref) {
  final enabled = ref.watch(
    appSettingsProvider.select((s) => s.remindersEnabled),
  );
  final chosen = ref.watch(reminderSettingsProvider);
  return enabled
      ? chosen
      : const ReminderSettings(sehri: false, iftar: false, prayers: false);
});

/// The reminder switches in Settings. Turning one on asks for notification
/// permission first if it was never given.
class RemindersController {
  const RemindersController(this._ref);

  final Ref _ref;

  /// False when the user refused notifications (the switch stays off).
  Future<bool> set(ReminderSettings next) async {
    final current = _ref.read(effectiveReminderSettingsProvider);
    final turningOn =
        (next.sehri && !current.sehri) ||
        (next.iftar && !current.iftar) ||
        (next.prayers && !current.prayers);
    final enabled = _ref.read(appSettingsProvider).remindersEnabled;
    if (turningOn && !enabled) {
      final granted = await _ref
          .read(notificationServiceProvider)
          .requestPermission();
      if (!granted) return false;
      // The other switches were shown off; start from just this one.
      await _ref
          .read(appSettingsProvider.notifier)
          .setRemindersEnabled(enabled: true);
    }
    await _ref.read(reminderSettingsProvider.notifier).set(next);
    return true;
  }

  Future<void> allowExactAlarms() async {
    await _ref.read(notificationServiceProvider).requestExactAlarms();
    _ref.invalidate(exactAlarmAllowedProvider);
  }
}

final remindersControllerProvider = Provider<RemindersController>(
  RemindersController.new,
);
