import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/clock_provider.dart';
import 'package:deensathi/core/utils/time_format.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:deensathi/features/prayer_times/presentation/prayer_labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PrayerListCard extends ConsumerWidget {
  const PrayerListCard({super.key, required this.schedule});

  final PrayerSchedule schedule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final now = switch (ref.watch(clockProvider)) {
      AsyncData(:final value) => value,
      _ => DateTime.now(),
    };
    final next = schedule.nextPrayer(now);
    final prayers = Prayer.values.where((p) => p != Prayer.sunrise).toList();

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (index, prayer) in prayers.indexed)
            Container(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.minTouchTarget,
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              decoration: BoxDecoration(
                color: prayer == next ? AppColors.primarySoft : null,
                border: index == 0
                    ? null
                    : const Border(top: BorderSide(color: AppColors.divider)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: AppText(
                      prayer == next
                          ? '${prayer.label(l10n)} · ${l10n.next}'
                          : prayer.label(l10n),
                      color: prayer == next ? AppColors.primary : null,
                      weight: prayer == next ? FontWeight.w700 : null,
                    ),
                  ),
                  AppText(
                    TimeFormat.clock(
                      schedule.times[prayer]!,
                      bangla: context.isBangla,
                    ),
                    color: prayer == next ? AppColors.primary : null,
                    weight: prayer == next ? FontWeight.w700 : null,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
