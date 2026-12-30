import 'package:deensathi/app/router/back_navigation.dart';
import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_nav_row.dart';
import 'package:deensathi/core/widgets/app_page.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/core/widgets/feature_off_view.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_account_controller.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_actions_controller.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_providers.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/hidden_members_controller.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_actions.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_card.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_detail_cards.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_feedback.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_juz_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One group: progress, the 30 juz, this member's share and the members.
class GroupDetailScreen extends ConsumerWidget {
  const GroupDetailScreen({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(featureFlagsProvider).groupKhatm) {
      return const FeatureOffView();
    }
    final account = ref.watch(groupAccountProvider);
    final live = ref.watch(groupProvider(groupId));
    final isBusy = ref.watch(groupActionsProvider(groupId));
    // While leaving, the group already refuses this user: keep the last
    // picture until the screen has closed.
    final group = isBusy || !live.hasError ? live.value : null;
    final me = account.value;

    if (group == null || me == null) {
      return AppPage(
        title: context.l10n.moreGroupKhatm,
        children: [
          if (live.error ?? account.error case final error?)
            GroupErrorView(
              groupId: groupId,
              error: error,
              onForgotten: context.goBack,
            )
          else
            AsyncValueView(value: live, data: (_) => const SizedBox.shrink()),
        ],
      );
    }
    return _Detail(
      group: group.hiding(
        ref.watch(hiddenMembersProvider),
        context.l10n.groupHiddenMember,
      ),
      uid: me.uid,
      canReport: !me.isBlocked,
      isBusy: isBusy,
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({
    required this.group,
    required this.uid,
    required this.canReport,
    required this.isBusy,
  });

  final GroupKhatm group;
  final String uid;
  final bool canReport;
  final bool isBusy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final actions = GroupActions(
      context,
      ref,
      group,
      uid,
      canReport: canReport,
    );
    final isOwner = group.isOwner(uid);
    return AppPage(
      title: group.name,
      subtitle: context.groupSummary(group, ref.watch(todayProvider)),
      actions: [
        if (group.status != GroupStatus.archived)
          AppIconButton(
            icon: Icons.person_add_alt_1_outlined,
            semanticLabel: l10n.groupInvite,
            onPressed: actions.openInvite,
          ),
        AppIconButton(
          icon: Icons.more_horiz_rounded,
          semanticLabel: l10n.groupMore,
          onPressed: actions.openMenu,
        ),
      ],
      children: [
        GroupProgressCard(group: group),
        const SizedBox(height: AppSpacing.md),
        ...switch (group.status) {
          GroupStatus.completed => [
            GroupNoticeCard(
              title: l10n.groupCompleteTitle,
              text: l10n.groupCompleteBody,
              action: isOwner ? l10n.groupNextRound : null,
              isBusy: isBusy,
              onAction: actions.startNextRound,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          GroupStatus.archived => [
            GroupNoticeCard(text: l10n.groupArchivedNotice),
            const SizedBox(height: AppSpacing.md),
          ],
          GroupStatus.active when group.awaitsSplit(uid) => [
            GroupNoticeCard(
              text: l10n.groupSplitCard,
              action: l10n.groupSplitNow,
              isBusy: isBusy,
              onAction: actions.splitEvenly,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          GroupStatus.active => const <Widget>[],
        },
        GroupJuzGrid(group: group, uid: uid, onTap: actions.openJuz),
        const SizedBox(height: AppSpacing.md),
        if (group.status == GroupStatus.active)
          GroupMyJuzCard(
            group: group,
            uid: uid,
            isBusy: isBusy,
            onDone: actions.markDone,
          ),
        AppSectionLabel(l10n.groupMembersTitle),
        GroupMembersCard(group: group, uid: uid, onTap: actions.openMember),
      ],
    );
  }
}
