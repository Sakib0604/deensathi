import 'package:deensathi/core/constants/app_urls.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/platform/links/link_opener.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_message.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/banners/presentation/controllers/banners_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The announcement and the "Get the Android app" card on Home. Takes no
/// space when neither shows.
class HomeBannersView extends ConsumerWidget {
  const HomeBannersView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banners = ref.watch(bannersControllerProvider);
    if (banners.isEmpty) return const SizedBox.shrink();
    final controller = ref.read(bannersControllerProvider.notifier);
    final l10n = context.l10n;
    final announcement = banners.announcement;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (announcement != null) ...[
          const SizedBox(height: AppSpacing.md),
          _Banner(
            tone: AppCardTone.accent,
            icon: Icons.campaign_outlined,
            iconColor: AppColors.accentText,
            semanticTitle: l10n.bannerAnnouncement,
            closeLabel: l10n.bannerClose,
            onClose: controller.closeAnnouncement,
            child: AppText(
              context.isBangla ? announcement.bn : announcement.en,
              color: AppColors.onAccentSoft,
            ),
          ),
        ],
        if (banners.getApp) ...[
          const SizedBox(height: AppSpacing.md),
          _Banner(
            tone: AppCardTone.soft,
            icon: Icons.android_rounded,
            iconColor: AppColors.primary,
            semanticTitle: l10n.getAppTitle,
            closeLabel: l10n.bannerClose,
            onClose: controller.closeGetApp,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  l10n.getAppTitle,
                  color: AppColors.primary,
                  weight: FontWeight.w700,
                ),
                AppText.label(
                  l10n.getAppBody,
                  color: AppColors.ink,
                  weight: FontWeight.w400,
                ),
                const SizedBox(height: AppSpacing.xs),
                AppButton(
                  label: l10n.getAppButton,
                  size: AppButtonSize.small,
                  icon: Icons.open_in_new_rounded,
                  onPressed: () => _openStore(context, ref),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  static Future<void> _openStore(BuildContext context, WidgetRef ref) async {
    final failed = context.l10n.linkOpenFailed;
    final messenger = ScaffoldMessenger.of(context);
    final opened = await ref.read(linkOpenerProvider).open(AppUrls.playStore);
    if (!opened) messenger.showMessage(failed);
  }
}

/// Icon, content and a close button on a tinted card.
class _Banner extends StatelessWidget {
  const _Banner({
    required this.tone,
    required this.icon,
    required this.iconColor,
    required this.semanticTitle,
    required this.closeLabel,
    required this.onClose,
    required this.child,
  });

  final AppCardTone tone;
  final IconData icon;
  final Color iconColor;
  final String semanticTitle;
  final String closeLabel;
  final VoidCallback onClose;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: semanticTitle,
      child: AppCard(
        tone: tone,
        padding: const EdgeInsetsDirectional.only(
          start: AppSpacing.md,
          top: AppSpacing.sm,
          bottom: AppSpacing.md,
          end: AppSpacing.xs,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: child,
              ),
            ),
            AppIconButton(
              icon: Icons.close_rounded,
              semanticLabel: closeLabel,
              onPressed: onClose,
            ),
          ],
        ),
      ),
    );
  }
}
