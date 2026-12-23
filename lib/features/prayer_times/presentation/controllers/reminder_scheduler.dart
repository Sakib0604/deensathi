import 'dart:ui' show Locale;

import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/core/platform/notification/notification_service.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/features/prayer_times/data/prayer_times_providers.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:deensathi/features/prayer_times/domain/entities/reminder_plan.dart';
import 'package:deensathi/features/prayer_times/presentation/prayer_labels.dart';
import 'package:deensathi/features/prayer_times/presentation/prayer_time_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The moment planning starts from (reminders before it are skipped).
/// Overridden in tests.
final reminderNowProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// The reminders that should be on the device now: empty when reminders
/// are off or unsupported (web). Recomputed when settings, the district,
/// the calculation, Ramadan or the date change.
final reminderPlanProvider = FutureProvider<List<PlannedReminder>>((ref) async {
  final service = ref.watch(notificationServiceProvider);
  final enabled = ref.watch(
    appSettingsProvider.select((s) => s.remindersEnabled),
  );
  final settings = ref.watch(reminderSettingsProvider);
  if (!service.isSupported || !enabled || !settings.any) return const [];

  final repo = ref.watch(prayerTimesRepositoryProvider);
  final period = ref.watch(ramadanPeriodProvider);
  final today = ref.watch(todayProvider);
  final days = <PrayerSchedule>[];
  for (var i = 0; i < ReminderPlanner.daysAhead; i++) {
    final date = DateTime(today.year, today.month, today.day + i);
    (await repo.scheduleFor(date)).fold(onOk: days.add, onErr: (_) {});
  }
  return ReminderPlanner.plan(
    days: days,
    isFastingDay: (d) => period.dayNumberOf(d) != null,
    settings: settings,
    now: ref.read(reminderNowProvider)(),
    maxCount: service.maxPending,
  );
});

/// Keeps the device's scheduled notifications equal to
/// [reminderPlanProvider], worded in the app language. Started once from
/// the app root; the app re-plans on every launch.
final reminderSyncProvider = Provider<void>((ref) {
  ref.listen(reminderPlanProvider, (_, next) {
    final plan = next.value;
    if (plan == null) return;
    final language = ref.read(appSettingsProvider).languageCode;
    final bangla = language == 'bn';
    final l10n = lookupAppLocalizations(Locale(language));
    final place = ref.read(selectedDistrictProvider)?.name(bangla: bangla);
    ref.read(notificationServiceProvider).replaceAll(
      [for (final r in plan) reminderText(r, l10n, bangla, place ?? '')],
      channels: ReminderChannelNames(
        fasting: l10n.reminderChannelFasting,
        prayer: l10n.reminderChannelPrayer,
      ),
    );
  }, fireImmediately: true);
});

/// The notification for [r] in the reader's language.
ScheduledReminder reminderText(
  PlannedReminder r,
  AppLocalizations l10n,
  bool bangla,
  String place,
) {
  String n(int v) => '$v'.withDigits(bangla: bangla);
  String clock(Prayer p) =>
      prayerClock(l10n, prayer: p, at: r.eventAt, bangla: bangla);
  final (title, body, channel) = switch (r.kind) {
    ReminderKind.sehri => (
      l10n.reminderSehriTitle(n(ReminderSettings.sehriLead.inMinutes)),
      l10n.reminderSehriBody(clock(Prayer.fajr), place),
      ReminderChannel.fasting,
    ),
    ReminderKind.iftar => (
      l10n.reminderIftarTitle(n(ReminderSettings.iftarLead.inMinutes)),
      l10n.reminderIftarBody(clock(Prayer.maghrib), place),
      ReminderChannel.fasting,
    ),
    ReminderKind.prayer => (
      l10n.reminderPrayerTitle(r.prayer!.label(l10n)),
      l10n.reminderPrayerBody(clock(r.prayer!), place),
      ReminderChannel.prayer,
    ),
  };
  return ScheduledReminder(
    id: r.id,
    at: r.at,
    title: title,
    body: body,
    channel: channel,
  );
}
