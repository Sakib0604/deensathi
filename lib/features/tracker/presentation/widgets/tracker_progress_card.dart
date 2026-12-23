import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/tracker/presentation/controllers/tracker_controller.dart';
import 'package:flutter/material.dart';

/// Cobalt card: how much of the selected day is done, and the fasting
/// streak.
class TrackerProgressCard extends StatelessWidget {
  const TrackerProgressCard({super.key, required this.state});

  final TrackerState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bangla = context.isBangla;
    String n(int v) => '$v'.withDigits(bangla: bangla);
    final day = n(state.selectedDay!);
    final done = state.doneCount;
    final total = TrackerState.totalCount;
    return AppCard(
      tone: AppCardTone.primary,
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText.label(
                    state.isViewingToday
                        ? l10n.trackerTodayProgress(day)
                        : l10n.trackerDayProgress(day),
                    color: AppColors.onPrimaryMuted,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  AppText.title(
                    l10n.trackerDoneCount(n(done), n(total)),
                    color: AppColors.onPrimary,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(
                      AppSizes.progressBar / 2,
                    ),
                    child: LinearProgressIndicator(
                      value: done / total,
                      minHeight: AppSizes.progressBar,
                      color: AppColors.accent,
                      backgroundColor: AppColors.onPrimaryTrack,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const VerticalDivider(width: 1, color: AppColors.onPrimaryDivider),
            const SizedBox(width: AppSpacing.sm),
            Semantics(
              label: l10n.trackerStreakLabel(n(state.streak)),
              excludeSemantics: true,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Gold on cobalt, as designed (the dark accentText is for
                  // light backgrounds).
                  AppText.title(n(state.streak), color: AppColors.accent),
                  AppText.caption(
                    l10n.trackerStreak,
                    color: AppColors.onPrimaryMuted,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
