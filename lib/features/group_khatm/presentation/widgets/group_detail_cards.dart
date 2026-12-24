import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_progress_bar.dart';
import 'package:flutter/material.dart';

/// Cobalt card: how much of the khatm is read.
class GroupProgressCard extends StatelessWidget {
  const GroupProgressCard({super.key, required this.group});

  final GroupKhatm group;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      tone: AppCardTone.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.label(
                      group.round == 1
                          ? l10n.groupProgress
                          : '${l10n.groupProgress} · '
                                '${l10n.groupRound(context.digits(group.round))}',
                      color: AppColors.onPrimaryMuted,
                    ),
                    AppText.title(
                      l10n.groupJuzDone(
                        context.digits(group.doneCount),
                        context.digits(GroupKhatm.juzCount),
                      ),
                      color: AppColors.onPrimary,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.groups_rounded, color: AppColors.accent),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          GroupProgressBar(done: group.doneCount, onPrimary: true),
        ],
      ),
    );
  }
}

/// This member's unread juz, with one button for the next one; or a hint to
/// take a free one.
class GroupMyJuzCard extends StatelessWidget {
  const GroupMyJuzCard({
    super.key,
    required this.group,
    required this.uid,
    required this.isBusy,
    required this.onDone,
  });

  final GroupKhatm group;
  final String uid;
  final bool isBusy;
  final ValueChanged<int> onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final unread = group.unreadOf(uid);
    if (unread.isEmpty) {
      return group.freeJuz.isEmpty
          ? const SizedBox.shrink()
          : AppText(
              l10n.groupPickHint,
              color: AppColors.inkMuted,
              align: TextAlign.center,
            );
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppText(
            l10n.groupYourJuz(unread.map(context.digits).join(', ')),
            weight: FontWeight.w700,
          ),
          AppText.caption(l10n.groupYourJuzSub, color: AppColors.inkMuted),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.groupFinishJuz(context.digits(unread.first)),
            icon: Icons.check_rounded,
            size: AppButtonSize.small,
            isLoading: isBusy,
            onPressed: () => onDone(unread.first),
          ),
        ],
      ),
    );
  }
}

/// A message with one button: share out the juz, start another khatm.
class GroupNoticeCard extends StatelessWidget {
  const GroupNoticeCard({
    super.key,
    required this.text,
    this.title,
    this.action,
    this.onAction,
    this.isBusy = false,
  });

  final String? title;
  final String text;
  final String? action;
  final VoidCallback? onAction;
  final bool isBusy;

  @override
  Widget build(BuildContext context) => AppCard(
    tone: AppCardTone.accent,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title case final title?)
          AppText.section(title, color: AppColors.onAccentSoft),
        AppText(text, color: AppColors.onAccentSoft),
        if (action case final action?) ...[
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: action,
            size: AppButtonSize.small,
            isLoading: isBusy,
            onPressed: onAction,
          ),
        ],
      ],
    ),
  );
}

/// Everyone in the group with their share. The owner taps a member for more.
class GroupMembersCard extends StatelessWidget {
  const GroupMembersCard({
    super.key,
    required this.group,
    required this.uid,
    required this.canReport,
    required this.onTap,
  });

  final GroupKhatm group;
  final String uid;
  final bool canReport;
  final ValueChanged<GroupMember> onTap;

  @override
  Widget build(BuildContext context) {
    final canOpen = canReport || group.canManageMembers(uid);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, member) in group.membersByJoining.indexed) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.divider),
            _MemberRow(
              group: group,
              member: member,
              isMe: member.uid == uid,
              onTap: canOpen && member.uid != uid ? () => onTap(member) : null,
            ),
          ],
        ],
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.group,
    required this.member,
    required this.isMe,
    required this.onTap,
  });

  final GroupKhatm group;
  final GroupMember member;
  final bool isMe;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final total = group.juzOf(member.uid).length;
    final done = total - group.unreadOf(member.uid).length;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.listRowTall),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      isMe ? '${member.name} (${l10n.groupMe})' : member.name,
                      weight: FontWeight.w600,
                      maxLines: 1,
                    ),
                    AppText.caption(
                      total == 0
                          ? l10n.groupMemberNoJuz
                          : l10n.groupMemberStats(
                              context.digits(done),
                              context.digits(total),
                            ),
                      color: AppColors.inkMuted,
                    ),
                  ],
                ),
              ),
              if (group.isOwner(member.uid)) GroupPill(l10n.groupOwner),
              if (onTap != null)
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.inkMuted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
