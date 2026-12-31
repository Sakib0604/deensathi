import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/settings/presentation/widgets/numbered_steps.dart';
import 'package:deensathi/features/settings/presentation/widgets/settings_scaffold.dart';
import 'package:flutter/material.dart';

/// Web on an iPhone or iPad: how to put the app on the home screen. Safari
/// has no button for it that a page could show.
class InstallGuideScreen extends StatelessWidget {
  const InstallGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsScaffold(
      title: l10n.homeScreenTitle,
      children: [
        AppText(l10n.installGuideIntro, color: AppColors.inkMuted),
        const SizedBox(height: AppSpacing.md),
        NumberedSteps(
          steps: [
            l10n.installGuideShare,
            l10n.installGuideAdd,
            l10n.installGuideConfirm,
            l10n.installGuideOpen,
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          tone: AppCardTone.soft,
          child: AppText(l10n.installGuideNote, color: AppColors.primary),
        ),
      ],
    );
  }
}
