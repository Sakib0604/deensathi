import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:flutter/material.dart';

class RemindersStep extends StatelessWidget {
  const RemindersStep({
    super.key,
    required this.isBusy,
    required this.onEnable,
    required this.onSkip,
  });

  final bool isBusy;
  final VoidCallback onEnable;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              const SizedBox(height: AppSpacing.md),
              Center(
                child: Container(
                  width: AppSizes.heroIcon,
                  height: AppSizes.heroIcon,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    size: AppSizes.heroIconGlyph,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppText.headline(l10n.remindersTitle, align: TextAlign.center),
              const SizedBox(height: AppSpacing.xxs),
              AppText(
                l10n.remindersBody,
                color: AppColors.inkMuted,
                align: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _ReminderRow(l10n.reminderBeforeSehri, AppColors.accent),
                    const Divider(height: 1, color: AppColors.divider),
                    _ReminderRow(l10n.reminderBeforeIftar, AppColors.accent),
                    const Divider(height: 1, color: AppColors.divider),
                    _ReminderRow(l10n.reminderPrayers, AppColors.primary),
                  ],
                ),
              ),
              // TODO(week2): Android battery-saver notice and help screen.
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: l10n.enableReminders,
          isLoading: isBusy,
          onPressed: onEnable,
        ),
        const SizedBox(height: AppSpacing.xs),
        Center(
          child: AppButton.text(
            label: l10n.notNow,
            onPressed: isBusy ? null : onSkip,
          ),
        ),
      ],
    );
  }
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow(this.text, this.bulletColor);

  final String text;
  final Color bulletColor;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.listRow),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: AppSizes.bullet,
              height: AppSizes.bullet,
              decoration: BoxDecoration(
                color: bulletColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: AppText(text)),
          ],
        ),
      ),
    );
  }
}
