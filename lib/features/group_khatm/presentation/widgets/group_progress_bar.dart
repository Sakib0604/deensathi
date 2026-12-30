import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:flutter/material.dart';

/// Read juz out of 30: gold on the cobalt card and once complete.
class GroupProgressBar extends StatelessWidget {
  const GroupProgressBar({
    super.key,
    required this.done,
    this.onPrimary = false,
  });

  final int done;
  final bool onPrimary;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: LinearProgressIndicator(
      value: done / GroupKhatm.juzCount,
      minHeight: AppSizes.progressBar,
      borderRadius: BorderRadius.circular(AppSizes.progressBar),
      color: onPrimary || done == GroupKhatm.juzCount
          ? AppColors.accent
          : AppColors.primary,
      backgroundColor: onPrimary ? AppColors.onPrimaryTrack : AppColors.divider,
    ),
  );
}

/// Small rounded label: "Complete", "Owner".
class GroupPill extends StatelessWidget {
  const GroupPill(this.label, {super.key, this.isGold = false});

  final String label;
  final bool isGold;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.xs,
      vertical: AppSpacing.xxs / 2,
    ),
    decoration: BoxDecoration(
      color: isGold ? AppColors.accentSoft : AppColors.primarySoft,
      borderRadius: BorderRadius.circular(AppSizes.badgeHeight),
    ),
    child: AppText.caption(
      label,
      color: isGold ? AppColors.accentText : AppColors.primary,
      weight: FontWeight.w600,
    ),
  );
}
