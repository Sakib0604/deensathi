import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/khatm/presentation/controllers/khatm_controller.dart';
import 'package:flutter/material.dart';

/// Today's goal as a ring, with − / + to record pages read.
class KhatmTodayCard extends StatelessWidget {
  const KhatmTodayCard({
    super.key,
    required this.state,
    required this.onAdd,
    required this.onRemove,
    required this.onRead,
  });

  final KhatmState state;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  /// Opens the Quran reader at the next page.
  final VoidCallback onRead;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bangla = context.isBangla;
    String n(int v) => '$v'.withDigits(bangla: bangla);
    final read = state.todayPages;
    final target = state.todayTarget;
    final plan = state.plan;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          AppText.label(
            l10n.khatmTodayGoal(n(state.today!)),
            color: AppColors.inkMuted,
          ),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            label: l10n.khatmRingLabel(n(read), n(target)),
            excludeSemantics: true,
            child: SizedBox.square(
              dimension: AppSizes.progressRing,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: target == 0 ? 1 : (read / target).clamp(0, 1),
                      strokeWidth: AppSizes.progressRingStroke,
                      strokeCap: StrokeCap.round,
                      color: AppColors.primary,
                      backgroundColor: AppColors.divider,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText.headline(n(read)),
                      AppText.caption(
                        l10n.khatmOfTarget(n(target)),
                        color: AppColors.inkMuted,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _RoundButton(
                icon: Icons.remove_rounded,
                label: l10n.khatmRemovePage,
                filled: false,
                onPressed: state.canRemovePage ? onRemove : null,
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: AppText(
                  l10n.khatmHowManyToday,
                  color: AppColors.inkMuted,
                  align: TextAlign.center,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _RoundButton(
                icon: Icons.add_rounded,
                label: l10n.khatmAddPage,
                filled: true,
                onPressed: state.canAddPage ? onAdd : null,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (plan.isComplete)
            AppText(
              l10n.khatmComplete,
              color: AppColors.primary,
              weight: FontWeight.w700,
              align: TextAlign.center,
            )
          else
            AppButton.secondary(
              label: l10n.khatmContinueFrom(n(plan.nextJuz), n(plan.nextPage)),
              icon: Icons.menu_book_rounded,
              onPressed: onRead,
            ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.label,
    required this.filled,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool filled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(AppSpacing.minTouchTarget),
        foregroundColor: filled ? AppColors.onPrimary : AppColors.ink,
        backgroundColor: filled ? AppColors.primary : AppColors.surface,
        disabledBackgroundColor: AppColors.divider,
        side: filled ? null : const BorderSide(color: AppColors.outline),
        shape: const CircleBorder(),
      ),
    );
  }
}
