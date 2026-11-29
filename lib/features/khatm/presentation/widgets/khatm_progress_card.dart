import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/khatm/domain/entities/khatm_plan.dart';
import 'package:deensathi/features/khatm/presentation/controllers/khatm_controller.dart';
import 'package:flutter/material.dart';

/// Whole-Quran progress bar and the days left.
class KhatmProgressCard extends StatelessWidget {
  const KhatmProgressCard({super.key, required this.state});

  final KhatmState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bangla = context.isBangla;
    String n(int v) => '$v'.withDigits(bangla: bangla);
    final plan = state.plan;
    final daysLeft = state.today == null
        ? plan.days
        : plan.daysLeftAfter(state.today!);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: AppText.section(l10n.khatmWhole)),
              AppText.caption(
                l10n.khatmPagesProgress(n(plan.pagesRead), n(plan.totalPages)),
                color: AppColors.inkMuted,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          KhatmBar(plan: plan),
          const SizedBox(height: AppSpacing.xs),
          AppText.caption(
            l10n.khatmDaysLeft(n(daysLeft)),
            color: AppColors.inkMuted,
          ),
        ],
      ),
    );
  }
}

/// Thin gold bar of pages read out of 604.
class KhatmBar extends StatelessWidget {
  const KhatmBar({super.key, required this.plan});

  final KhatmPlan plan;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.progressBar / 2),
      child: LinearProgressIndicator(
        value: plan.pagesRead / plan.totalPages,
        minHeight: AppSizes.progressBar,
        color: AppColors.accent,
        backgroundColor: AppColors.divider,
      ),
    );
  }
}
