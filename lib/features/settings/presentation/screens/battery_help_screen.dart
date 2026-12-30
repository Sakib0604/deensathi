import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/settings/presentation/widgets/settings_scaffold.dart';
import 'package:flutter/material.dart';

/// Android: steps to stop battery savers from blocking reminders.
class BatteryHelpScreen extends StatelessWidget {
  const BatteryHelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bangla = context.isBangla;
    final steps = [
      l10n.batteryHelpStepBattery,
      l10n.batteryHelpStepExact,
      l10n.batteryHelpStepXiaomi,
      l10n.batteryHelpStepSamsung,
      l10n.batteryHelpStepOther,
    ];
    return SettingsScaffold(
      title: l10n.batteryHelpTitle,
      children: [
        AppText(l10n.batteryHelpIntro, color: AppColors.inkMuted),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            children: [
              for (final (i, step) in steps.indexed) ...[
                if (i > 0) const SizedBox(height: AppSpacing.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: AppSizes.numberTile,
                      height: AppSizes.numberTile,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      child: AppText.label(
                        '${i + 1}'.withDigits(bangla: bangla),
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: AppText(step)),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          tone: AppCardTone.soft,
          child: AppText(l10n.batteryHelpOpenApp, color: AppColors.primary),
        ),
      ],
    );
  }
}
