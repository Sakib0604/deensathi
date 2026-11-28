import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/clock_provider.dart';
import 'package:deensathi/core/utils/time_format.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Cobalt hero card. Only this widget rebuilds every second.
class CountdownCard extends ConsumerWidget {
  const CountdownCard({super.key, required this.schedule});

  final PrayerSchedule schedule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bangla = context.isBangla;
    final now = switch (ref.watch(clockProvider)) {
      AsyncData(:final value) => value,
      _ => DateTime.now(),
    };
    final next = schedule.nextFastingEvent(now);

    return AppCard(
      tone: AppCardTone.primary,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            next?.event == FastingEvent.sehriEnd
                ? l10n.timeUntilSehri
                : l10n.timeUntilIftar,
            color: AppColors.onPrimaryMuted,
          ),
          const SizedBox(height: AppSpacing.xs),
          AppText.countdown(
            TimeFormat.countdown(
              next == null ? Duration.zero : next.at.difference(now),
              bangla: bangla,
            ),
            color: AppColors.onPrimary,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _TimeTile(
                  label: l10n.sehriEnds,
                  value: TimeFormat.clock(schedule.sehriEnd, bangla: bangla),
                ),
              ),
              const SizedBox(width: AppSpacing.sm - 2),
              Expanded(
                child: _TimeTile(
                  label: l10n.iftar,
                  value: TimeFormat.clock(schedule.iftar, bangla: bangla),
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
        vertical: AppSpacing.sm - 2,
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
