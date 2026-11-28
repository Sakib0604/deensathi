import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/clock_provider.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:deensathi/features/prayer_times/presentation/prayer_labels.dart';
import 'package:deensathi/features/prayer_times/presentation/prayer_time_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Today's five prayers; the next one is highlighted with a "next" pill.
class PrayerListCard extends ConsumerWidget {
  const PrayerListCard({super.key, required this.schedule});

  final PrayerSchedule schedule;

  static final List<Prayer> _prayers = Prayer.values
      .where((p) => p != Prayer.sunrise)
      .toList(growable: false);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = switch (ref.watch(clockProvider)) {
      AsyncData(:final value) => value,
      _ => DateTime.now(),
    };
    final next = schedule.nextPrayer(now);

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (index, prayer) in _prayers.indexed)
            _PrayerRow(
              prayer: prayer,
              at: schedule.times[prayer]!,
              isNext: prayer == next,
              isFirst: index == 0,
            ),
        ],
      ),
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.prayer,
    required this.at,
    required this.isNext,
    required this.isFirst,
  });

  final Prayer prayer;
  final DateTime at;
  final bool isNext;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = isNext ? AppColors.primary : null;
    final weight = isNext ? FontWeight.w700 : null;
    return Container(
      constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: isNext ? AppColors.primarySoft : null,
        border: isFirst
            ? null
            : const Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: AppText(
                    prayer.label(l10n),
                    color: color,
                    weight: weight,
                  ),
                ),
                if (isNext) ...[
                  const SizedBox(width: AppSpacing.xs),
                  const _NextPill(),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          AppText(
            prayerClock(l10n, prayer: prayer, at: at, bangla: context.isBangla),
            color: color,
            weight: weight,
          ),
        ],
      ),
    );
  }
}

class _NextPill extends StatelessWidget {
  const _NextPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.badgeHeight),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppSizes.badgeHeight / 2),
      ),
      child: AppText.caption(
        context.l10n.next,
        color: AppColors.onPrimary,
        weight: FontWeight.w600,
      ),
    );
  }
}
