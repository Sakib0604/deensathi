import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/calendar/hijri_date.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/core/platform/home_widget/home_widget_service.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/utils/time_format.dart';
import 'package:deensathi/features/prayer_times/data/prayer_times_providers.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:deensathi/features/prayer_times/domain/entities/widget_timeline.dart';
import 'package:deensathi/features/prayer_times/presentation/prayer_labels.dart';
import 'package:deensathi/features/prayer_times/presentation/prayer_time_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The moment the timeline starts from. Overridden in tests.
final widgetNowProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Everything the home-screen widgets show for the coming days, as JSON
/// already worded in the app language. Null when there is nothing to send:
/// widgets unsupported, or the user hasn't finished onboarding.
final homeWidgetPayloadProvider = FutureProvider<String?>((ref) async {
  final service = ref.watch(homeWidgetServiceProvider);
  final settings = ref.watch(
    appSettingsProvider.select((s) => (s.hasOnboarded, s.languageCode)),
  );
  final (hasOnboarded, language) = settings;
  if (!service.isSupported || !hasOnboarded) return null;

  final l10n = lookupAppLocalizations(Locale(language));
  if (!ref.watch(featureFlagsProvider.select((f) => f.widget))) {
    return jsonEncode({'message': l10n.featureOff, 'steps': const <Object>[]});
  }

  final repo = ref.watch(prayerTimesRepositoryProvider);
  final period = ref.watch(ramadanPeriodProvider);
  final hijriOffset = ref.watch(hijriDayOffsetProvider);
  final today = ref.watch(todayProvider);
  final bangla = language == 'bn';
  final place = ref.watch(selectedDistrictProvider)?.name(bangla: bangla) ?? '';

  // One more day than shown: the last evening needs "tomorrow".
  final days = <PrayerSchedule>[];
  for (var i = 0; i <= WidgetTimeline.daysAhead; i++) {
    final date = DateTime(today.year, today.month, today.day + i);
    final day = (await repo.scheduleFor(
      date,
    )).fold<PrayerSchedule?>(onOk: (d) => d, onErr: (_) => null);
    if (day == null) break;
    days.add(day);
  }
  final steps = WidgetTimeline.build(
    days: days,
    isFastingDay: (d) => period.dayNumberOf(d) != null,
    now: ref.read(widgetNowProvider)(),
  );
  final text = _WidgetText(l10n, bangla: bangla, place: place);
  return jsonEncode({
    // Shown once the steps run out.
    'message': l10n.widgetOpenApp,
    'prayers': [for (final p in WidgetTimeline.prayers) p.label(l10n)],
    'steps': [
      for (final step in steps)
        text.step(step, _hijri(step.day.date, period.dayNumberOf, hijriOffset)),
    ],
  });
});

/// In Ramadan the date follows the (possibly announced) start, as on Home.
HijriDate _hijri(
  DateTime date,
  int? Function(DateTime) ramadanDayOf,
  int offset,
) {
  final hijri = HijriDate.fromGregorian(date, dayOffset: offset);
  final day = ramadanDayOf(date);
  return day == null ? hijri : HijriDate(hijri.year, HijriDate.ramadan, day);
}

/// Keeps the home-screen widgets equal to [homeWidgetPayloadProvider].
/// Started once from the app root.
final homeWidgetSyncProvider = Provider<void>((ref) {
  ref.listen(homeWidgetPayloadProvider, (previous, next) {
    final payload = next.value;
    if (payload == null || payload == previous?.value) return;
    ref.read(homeWidgetServiceProvider).update(payload);
  }, fireImmediately: true);
});

/// Words one step. The keys are read by `PrayerWidgetData.kt`.
class _WidgetText {
  const _WidgetText(this.l10n, {required this.bangla, required this.place});

  final AppLocalizations l10n;
  final bool bangla;
  final String place;

  Map<String, Object> step(WidgetStep s, HijriDate hijri) => {
    'until': s.until.millisecondsSinceEpoch,
    'target': s.target.millisecondsSinceEpoch,
    'label': switch (s.fastingEvent) {
      FastingEvent.sehriEnd => l10n.timeUntilSehri,
      FastingEvent.iftar => l10n.timeUntilIftar,
      null => l10n.widgetNext(s.nextPrayer.label(l10n)),
    },
    'event': switch (s.fastingEvent) {
      FastingEvent.sehriEnd => l10n.widgetEvent(
        l10n.sehriEnds,
        _clock(Prayer.fajr, s.target),
      ),
      FastingEvent.iftar => l10n.widgetEvent(
        l10n.iftar,
        _clock(Prayer.maghrib, s.target),
      ),
      null => l10n.widgetEvent(
        s.nextPrayer.label(l10n),
        _clock(s.nextPrayer, s.nextPrayerAt),
      ),
    },
    'place': l10n.widgetPlaceDate(
      place,
      '${hijri.day}'.withDigits(bangla: bangla),
      l10n.hijriMonth('${hijri.month}'),
    ),
    'times': [
      for (final p in WidgetTimeline.prayers)
        switch (s.day.times[p]) {
          final at? => TimeFormat.clock(at, bangla: bangla),
          null => '',
        },
    ],
    'highlight': switch (s.highlighted) {
      final p? => WidgetTimeline.prayers.indexOf(p),
      null => -1,
    },
    'nextLabel': l10n.widgetNext(s.nextPrayer.label(l10n)),
    'nextTime': _clock(s.nextPrayer, s.nextPrayerAt),
    'iftarLabel': l10n.iftar,
    'iftarTime': TimeFormat.clock(s.fastingDay.iftar, bangla: bangla),
  };

  String _clock(Prayer prayer, DateTime at) =>
      prayerClock(l10n, prayer: prayer, at: at, bangla: bangla);
}
