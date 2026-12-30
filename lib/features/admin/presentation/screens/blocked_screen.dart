import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/moderation_controllers.dart';
import 'package:deensathi/features/admin/presentation/widgets/admin_page.dart';
import 'package:deensathi/features/admin/presentation/widgets/moderation_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Everyone who is blocked, to undo a mistake. Names are gone by then, so
/// the id (also in the audit log) tells them apart.
class BlockedScreen extends ConsumerWidget {
  const BlockedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBusy = ref.watch(moderationControllerProvider);
    return AdminListPage(
      title: AdminText.blocked,
      empty: AdminText.blockedEmpty,
      value: ref.watch(blockedUsersProvider),
      onRefresh: () => ref.invalidate(blockedUsersProvider),
      row: (user) => AppCard(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(user.uid, weight: FontWeight.w600),
                  AppText.caption(
                    AdminText.inGroups(user.groupIds.length),
                    color: AppColors.inkMuted,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppButton.secondary(
              label: AdminText.unblock,
              size: AppButtonSize.small,
              expand: false,
              onPressed: isBusy
                  ? null
                  : () => ModerationActions(context, ref).unblock(user.uid),
            ),
          ],
        ),
      ),
    );
  }
}
