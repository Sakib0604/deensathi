import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/home/presentation/controllers/announcement_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The owner's message to everybody (Remote Config). Takes no space without
/// one, or once the user closed it.
class AnnouncementCard extends ConsumerWidget {
  const AnnouncementCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcement = ref.watch(announcementProvider);
    if (announcement == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: AppCard(
        tone: AppCardTone.soft,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xxs,
          AppSpacing.xxs,
          AppSpacing.xxs,
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: AppText(
                  context.isBangla ? announcement.bn : announcement.en,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
            AppIconButton(
              icon: Icons.close_rounded,
              semanticLabel: context.l10n.announcementClose,
              onPressed: ref.read(announcementProvider.notifier).close,
            ),
          ],
        ),
      ),
    );
  }
}
