import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_nav_row.dart';
import 'package:deensathi/core/widgets/app_sheet.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_input.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_deadline_choices.dart';
import 'package:flutter/material.dart';

enum JuzAction { claim, markDone, undoDone, release, assign }

enum MemberAction { handOver, remove, report, hide, show }

enum GroupMenuAction { settings, splitEvenly, report, leave, delete }

enum InviteAction { copyLink, copyCode, replace }

/// Who has juz [number], and what this member may do with it.
Future<JuzAction?> showJuzSheet(
  BuildContext context,
  GroupKhatm group,
  int number,
  String uid,
) {
  final l10n = context.l10n;
  final isMine = group.juz[number]?.uid == uid;
  final reader = group.members[group.juz[number]?.uid]?.name;
  final state = switch (group.viewOf(number, uid)) {
    JuzView.free => l10n.groupJuzFree,
    JuzView.mine => l10n.groupJuzMine,
    JuzView.taken => l10n.groupJuzTakenBy(reader ?? ''),
    JuzView.done when isMine => l10n.groupJuzMineDone,
    // Read by someone who has left since.
    JuzView.done when reader == null => l10n.groupLegendDone,
    JuzView.done => l10n.groupJuzDoneBy(reader!),
  };
  return showAppSheet<JuzAction>(
    context,
    title: l10n.groupJuz(context.digits(number)),
    builder: (context) => _Choices<JuzAction>(
      body: state,
      choices: [
        if (group.canClaim(number, uid))
          (JuzAction.claim, l10n.groupTake, AppButtonVariant.primary),
        if (group.canMarkDone(number, uid))
          (JuzAction.markDone, l10n.groupMarkDone, AppButtonVariant.primary),
        if (group.canUndoDone(number, uid))
          (JuzAction.undoDone, l10n.groupUndoDone, AppButtonVariant.secondary),
        if (group.isOwner(uid) && group.canAssign(number, uid))
          (JuzAction.assign, l10n.groupAssign, AppButtonVariant.secondary),
        if (group.canRelease(number, uid) && !group.isFree(number))
          (
            JuzAction.release,
            isMine ? l10n.groupRelease : l10n.groupReleaseOther,
            AppButtonVariant.secondary,
          ),
      ],
    ),
  );
}

/// The member who gets juz [number]; whoever has it now isn't offered.
Future<String?> showAssignSheet(
  BuildContext context,
  GroupKhatm group,
  int number,
) => showAppSheet<String>(
  context,
  title: context.l10n.groupAssignTitle(context.digits(number)),
  builder: (context) => Column(
    children: [
      for (final (i, member)
          in group.membersByJoining
              .where((m) => m.uid != group.juz[number]?.uid)
              .indexed)
        AppNavRow(
          label: member.name,
          value: context.digits(group.juzOf(member.uid).length),
          isFirst: i == 0,
          onTap: () => Navigator.of(context).pop(member.uid),
        ),
    ],
  ),
);

/// What the user can do about another member; only the owner manages them.
Future<MemberAction?> showMemberSheet(
  BuildContext context,
  GroupMember member, {
  required bool canManage,
  required bool canReport,
}) => showAppSheet<MemberAction>(
  context,
  title: member.name,
  builder: (context) => _Choices<MemberAction>(
    choices: [
      if (canManage)
        (
          MemberAction.handOver,
          context.l10n.groupHandOver,
          AppButtonVariant.secondary,
        ),
      (
        member.isHidden ? MemberAction.show : MemberAction.hide,
        member.isHidden ? context.l10n.groupShow : context.l10n.groupHide,
        AppButtonVariant.secondary,
      ),
      if (canReport)
        (
          MemberAction.report,
          context.l10n.groupReport,
          AppButtonVariant.secondary,
        ),
      if (canManage)
        (
          MemberAction.remove,
          context.l10n.groupRemove,
          AppButtonVariant.danger,
        ),
    ],
  ),
);

Future<GroupMenuAction?> showGroupMenu(
  BuildContext context,
  GroupKhatm group,
  String uid, {
  required bool canReport,
}) {
  final l10n = context.l10n;
  final isOwner = group.isOwner(uid);
  return showAppSheet<GroupMenuAction>(
    context,
    title: group.name,
    builder: (context) => _Choices<GroupMenuAction>(
      choices: [
        if (isOwner && group.status != GroupStatus.archived)
          (
            GroupMenuAction.settings,
            l10n.groupSettings,
            AppButtonVariant.secondary,
          ),
        if (isOwner && group.status == GroupStatus.active)
          (
            GroupMenuAction.splitEvenly,
            l10n.groupSplitNow,
            AppButtonVariant.secondary,
          ),
        if (canReport && !isOwner)
          (
            GroupMenuAction.report,
            l10n.groupReportGroup,
            AppButtonVariant.secondary,
          ),
        (GroupMenuAction.leave, l10n.groupLeave, AppButtonVariant.danger),
        if (isOwner)
          (GroupMenuAction.delete, l10n.groupDelete, AppButtonVariant.danger),
      ],
    ),
  );
}

/// The invite code, to copy; the owner can also replace it.
Future<InviteAction?> showInviteSheet(
  BuildContext context,
  GroupKhatm group,
  String uid,
) => showAppSheet<InviteAction>(
  context,
  title: context.l10n.groupInviteCode,
  builder: (context) => _Choices<InviteAction>(
    body: context.l10n.groupInviteBody,
    highlight: group.inviteCode,
    choices: [
      (
        InviteAction.copyLink,
        context.l10n.groupCopyLink,
        AppButtonVariant.primary,
      ),
      (
        InviteAction.copyCode,
        context.l10n.groupCopyCode,
        AppButtonVariant.secondary,
      ),
      if (group.isOwner(uid) && group.status != GroupStatus.archived)
        (
          InviteAction.replace,
          context.l10n.groupNewCode,
          AppButtonVariant.secondary,
        ),
    ],
  ),
);

/// When the next khatm should be finished.
Future<GroupDeadline?> showNextRoundSheet(BuildContext context) =>
    showAppSheet<GroupDeadline>(
      context,
      title: context.l10n.groupNextRound,
      builder: (context) => GroupDeadlineChoices(
        selected: null,
        onSelect: (deadline) => Navigator.of(context).pop(deadline),
      ),
    );

/// Text over a column of buttons; a tap closes the sheet with its value.
class _Choices<T> extends StatelessWidget {
  const _Choices({required this.choices, this.body, this.highlight});

  final String? body;
  final String? highlight;
  final List<(T, String, AppButtonVariant)> choices;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      if (body case final body?) AppText(body, color: AppColors.inkMuted),
      if (highlight case final highlight?)
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: const BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: AppRadius.inputAll,
          ),
          // Selectable, for browsers that refuse the copy button.
          child: SelectionArea(
            child: AppText(
              highlight,
              color: AppColors.primary,
              weight: FontWeight.w700,
              align: TextAlign.center,
            ),
          ),
        ),
      for (final (value, label, variant) in choices)
        AppButton(
          label: label,
          variant: variant,
          onPressed: () => Navigator.of(context).pop(value),
        ),
    ],
  );
}
