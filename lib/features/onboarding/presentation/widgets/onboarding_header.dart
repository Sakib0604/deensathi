import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:flutter/material.dart';

/// Back button, progress dots and "2/3" on every onboarding step.
class OnboardingHeader extends StatelessWidget {
  const OnboardingHeader({
    super.key,
    required this.current,
    required this.total,
    this.onBack,
  });

  final int current;
  final int total;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final bangla = context.isBangla;
    String digits(int n) => '$n'.withDigits(bangla: bangla);
    return SizedBox(
      height: AppSpacing.minTouchTarget,
      child: Row(
        children: [
          SizedBox(
            width: AppSpacing.minTouchTarget,
            child: onBack == null
                ? null
                : AppIconButton.back(
                    semanticLabel: context.l10n.back,
                    onPressed: onBack,
                  ),
          ),
          Expanded(
            child: Semantics(
              label: context.l10n.onboardingProgress(
                digits(current),
                digits(total),
              ),
              child: ExcludeSemantics(child: _Dots(current, total)),
            ),
          ),
          SizedBox(
            width: AppSpacing.minTouchTarget,
            child: ExcludeSemantics(
              child: AppText.caption(
                '${digits(current)}/${digits(total)}',
                color: AppColors.inkMuted,
                align: TextAlign.end,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots(this.current, this.total);

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 1; i <= total; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs / 2),
            width: i == current ? AppSizes.stepDotActive : AppSizes.stepDot,
            height: AppSizes.stepDot,
            decoration: BoxDecoration(
              color: i <= current ? AppColors.primary : AppColors.disabled,
              borderRadius: BorderRadius.circular(AppSizes.stepDot / 2),
            ),
          ),
      ],
    );
  }
}
