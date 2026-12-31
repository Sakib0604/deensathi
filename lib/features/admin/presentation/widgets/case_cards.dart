import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/admin/domain/entities/moderation.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/moderation_controllers.dart';
import 'package:deensathi/features/admin/presentation/widgets/admin_page.dart';
import 'package:deensathi/features/admin/presentation/widgets/moderation_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One person, with reset and block. Null when deleted.
class PersonCard extends ConsumerWidget {
  const PersonCard({
    super.key,
    required this.user,
    this.label = AdminText.personTitle,
  });

  final ModeratedUser? user;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = this.user;
    if (user == null) {
      return const AppCard(child: AppText(AdminText.personGone));
    }
    final actions = ModerationActions(context, ref);
    return _CaseCard(
      label: label,
      name: user.name,
      detail: AdminText.inGroups(user.groupIds.length),
      badge: user.isBlocked ? AdminText.isBlocked : null,
      buttons: [
        if (!user.hasNeutralName)
          (
            AdminText.resetUserName,
            AppButtonVariant.secondary,
            () => actions.resetUserName(user.uid),
          ),
        if (user.isBlocked)
          (
            AdminText.unblock,
            AppButtonVariant.secondary,
            () => actions.unblock(user.uid),
          )
        else
          (
            AdminText.block,
            AppButtonVariant.danger,
            () => actions.block(user.uid),
          ),
      ],
    );
  }
}

/// One group, with its members. Null when deleted.
class GroupCard extends ConsumerWidget {
  const GroupCard({
    super.key,
    required this.group,
    required this.onOpenMember,
    this.reportedUid,
  });

  final ModeratedGroup? group;
  final void Function(String uid) onOpenMember;
  final String? reportedUid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = this.group;
    if (group == null) {
      return const AppCard(child: AppText(AdminText.groupGone));
    }
    final actions = ModerationActions(context, ref);
    return _CaseCard(
      label: AdminText.groupTitle,
      name: group.name,
      detail: AdminText.groupSummary(group.members.length, group.doneCount),
      buttons: [
        if (!group.hasNeutralName)
          (
            AdminText.resetGroupName,
            AppButtonVariant.secondary,
            () => actions.resetGroupName(group.id),
          ),
        (
          AdminText.deleteGroup,
          AppButtonVariant.danger,
          () => actions.deleteGroup(group.id),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText.label(
            AdminText.membersTitle,
            color: AppColors.inkMuted,
          ),
          for (final MapEntry(key: uid, value: name) in group.members.entries)
            InkWell(
              onTap: () => onOpenMember(uid),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSpacing.minTouchTarget,
                ),
                child: Row(
                  spacing: AppSpacing.xs,
                  children: [
                    Flexible(child: AppText(name)),
                    if (uid == group.ownerUid)
                      const AdminBadge(AdminText.owner),
                    if (uid == reportedUid)
                      const AdminBadge(AdminText.reported, isWarning: true),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CaseCard extends ConsumerWidget {
  const _CaseCard({
    required this.label,
    required this.name,
    required this.detail,
    required this.buttons,
    this.badge,
    this.child,
  });

  final String label;
  final String name;
  final String detail;
  final String? badge;
  final List<(String, AppButtonVariant, VoidCallback)> buttons;
  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBusy = ref.watch(moderationControllerProvider);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: AppText.label(label, color: AppColors.inkMuted)),
              if (badge case final badge?) AdminBadge(badge, isWarning: true),
            ],
          ),
          AppText.section(name),
          AppText.caption(detail, color: AppColors.inkMuted),
          if (child case final child?) ...[
            const SizedBox(height: AppSpacing.md),
            child,
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final (label, variant, onPressed) in buttons)
                AppButton(
                  label: label,
                  variant: variant,
                  size: AppButtonSize.small,
                  expand: false,
                  onPressed: isBusy ? null : onPressed,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
