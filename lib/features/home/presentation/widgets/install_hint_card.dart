import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/platform/web_app/web_app.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/home/presentation/controllers/install_hint_controller.dart';
import 'package:deensathi/features/home/presentation/install_hint_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Web only: get the Android app, or put this one on the iPhone's home
/// screen. Takes no space elsewhere or once closed.
class InstallHintCard extends ConsumerWidget {
  const InstallHintCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hint = ref.watch(homeInstallHintProvider);
    if (hint == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final (title, body) = switch (hint) {
      InstallHint.androidApp => (l10n.androidAppTitle, l10n.androidAppBody),
      InstallHint.homeScreen => (l10n.homeScreenTitle, l10n.homeScreenBody),
    };
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: AppCard(
        onTap: () => openInstallHint(context, ref, hint),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xxs,
          AppSpacing.xxs,
          AppSpacing.xxs,
        ),
        child: Row(
          children: [
            const Icon(Icons.install_mobile_rounded, color: AppColors.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      title,
                      weight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                    AppText.caption(body, color: AppColors.inkMuted),
                  ],
                ),
              ),
            ),
            AppIconButton(
              icon: Icons.close_rounded,
              semanticLabel: l10n.announcementClose,
              onPressed: ref.read(homeInstallHintProvider.notifier).close,
            ),
          ],
        ),
      ),
    );
  }
}
