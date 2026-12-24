import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/clock_provider.dart';
import 'package:deensathi/core/utils/time_format.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:deensathi/features/prayer_times/presentation/prayer_labels.dart';
import 'package:deensathi/features/prayer_times/presentation/prayer_time_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Cobalt hero card. Only this widget rebuilds every second.
///
/// In Ramadan it counts down to Sehri end or Iftar (tomorrow's Sehri after
/// Iftar); the rest of the year to the next prayer.
class CountdownCard extends ConsumerWidget {
  const CountdownCard({
    super.key,
    required this.schedules,
    required this.isRamadan,
    this.compact = false,
  });

  final DaySchedules schedules;
  final bool isRamadan;

  /// Less padding, so today's prayers show on a short phone.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bangla = context.isBangla;
    final now = switch (ref.watch(clockProvider)) {
      AsyncData(:final value) => value,
      _ => DateTime.now(),
    };

    final String label;
    final DateTime target;
    if (isRamadan) {
      final next = schedules.nextFastingEvent(now);
      label = next.event == FastingEvent.sehriEnd
          ? l10n.timeUntilSehri
          : l10n.timeUntilIftar;
      target = next.at;
    } else {
      final next = schedules.nextPrayer(now);
      label = l10n.nextPrayerIs(next.prayer.label(l10n));
      target = next.at;
    }
    final day = schedules.fastingDay(now);

    return AppCard(
      tone: AppCardTone.primary,
      padding: EdgeInsets.all(compact ? AppSpacing.md : AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.nightlight_round,
                size: AppSpacing.lg,
                color: AppColors.accent,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: AppText(label, color: AppColors.onPrimaryMuted)),
            ],
          ),
          SizedBox(height: compact ? AppSpacing.xxs : AppSpacing.sm),
          AppText.countdown(
            TimeFormat.countdown(target.difference(now), bangla: bangla),
            color: AppColors.onPrimary,
          ),
          SizedBox(height: compact ? AppSpacing.xs : AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _TimeTile(
                  label: l10n.sehriEnds,
                  value: prayerClock(
                    l10n,
                    prayer: Prayer.fajr,
                    at: day.sehriEnd,
                    bangla: bangla,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _TimeTile(
                  label: l10n.iftar,
                  value: prayerClock(
                    l10n,
                    prayer: Prayer.maghrib,
                    at: day.iftar,
                    bangla: bangla,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.onPrimary.withValues(alpha: 0.10),
        borderRadius: AppRadius.inputAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText.caption(label, color: AppColors.onPrimaryMuted),
          AppText.section(value, color: AppColors.onPrimary),
        ],
      ),
    );
  }
}
