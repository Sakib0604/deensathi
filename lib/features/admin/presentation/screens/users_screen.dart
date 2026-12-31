import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/features/admin/domain/entities/moderation.dart';
import 'package:deensathi/features/admin/domain/entities/subject.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/moderation_controllers.dart';
import 'package:deensathi/features/admin/presentation/widgets/admin_page.dart';
import 'package:deensathi/features/admin/presentation/widgets/lookup_card.dart';
import 'package:deensathi/features/admin/presentation/widgets/moderation_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Find one person or group, and everyone who is blocked. There is no list
/// of all users on purpose: the rules allow it to nobody.
class UsersScreen extends ConsumerWidget {
  const UsersScreen({super.key, required this.onOpen});

  final void Function(Subject) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AdminPage(
    title: AdminText.users,
    onRefresh: () => ref.invalidate(blockedUsersProvider),
    children: [
      LookupCard(onFound: onOpen),
      const SizedBox(height: AppSpacing.lg),
      const AppText.section(AdminText.blocked),
      const SizedBox(height: AppSpacing.sm),
      AsyncValueView(
        value: ref.watch(blockedUsersProvider),
        onRetry: () => ref.invalidate(blockedUsersProvider),
        data: (users) => users.isEmpty
            ? const AppCard(child: AppText(AdminText.blockedEmpty))
            : Column(
                spacing: AppSpacing.sm,
                children: [
                  for (final user in users)
                    _BlockedCard(
                      user: user,
                      onTap: () => onOpen(PersonSubject(user.uid)),
                    ),
                ],
              ),
      ),
    ],
  );
}

/// Names are gone by then, so the id (also in the audit log) tells the
/// blocked apart.
class _BlockedCard extends ConsumerWidget {
  const _BlockedCard({required this.user, required this.onTap});

  final ModeratedUser user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBusy = ref.watch(moderationControllerProvider);
    return AppCard(
      onTap: onTap,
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
    );
  }
}
