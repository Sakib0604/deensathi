import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_account_controller.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_providers.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_feedback.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// One group in the list: name, members, time left and progress.
class GroupCard extends ConsumerWidget {
  const GroupCard({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = ref.watch(groupProvider(groupId));
    if (group.error case final error?) {
      return AppCard(
        child: GroupErrorView(groupId: groupId, error: error),
      );
    }
    return AsyncValueView(
      value: group,
      data: (group) => _Loaded(group, today: ref.watch(todayProvider)),
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded(this.group, {required this.today});

  final GroupKhatm group;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final done = context.digits(group.doneCount);
    final total = context.digits(GroupKhatm.juzCount);
    return AppCard(
      onTap: () => context.push(RoutePaths.group(group.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(group.name, weight: FontWeight.w700, maxLines: 2),
                    AppText.caption(
                      context.groupSummary(group, today),
                      color: AppColors.inkMuted,
                    ),
                  ],
                ),
              ),
              if (group.status != GroupStatus.active) ...[
                const SizedBox(width: AppSpacing.xs),
                GroupPill(
                  group.status == GroupStatus.completed
                      ? l10n.groupCompletedPill
                      : l10n.groupArchivedPill,
                  isGold: group.status == GroupStatus.completed,
                ),
              ],
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.inkMuted,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(child: GroupProgressBar(done: group.doneCount)),
              const SizedBox(width: AppSpacing.sm),
              AppText.label(
                '$done / $total',
                semanticsLabel: l10n.groupJuzDone(done, total),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Why a group can't be shown. One the user is no longer in can be taken off
/// their list; anything else can be tried again.
class GroupErrorView extends ConsumerWidget {
  const GroupErrorView({
    super.key,
    required this.groupId,
    required this.error,
    this.onForgotten,
  });

  final String groupId;
  final Object error;
  final VoidCallback? onForgotten;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failure = error is AppFailure ? error as AppFailure : null;
    final isGone =
        failure?.type == FailureType.forbidden ||
        failure?.type == FailureType.notFound;
    if (!isGone) {
      return AppErrorView(
        failure: failure,
        onRetry: () => ref
          ..invalidate(groupAccountProvider)
          ..invalidate(groupProvider(groupId)),
      );
    }
    final isListed = ref.watch(
      groupAccountProvider.select(
        (a) => a.value?.groupIds.contains(groupId) ?? false,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(context.l10n.groupGone, color: AppColors.inkMuted),
        if (isListed)
          AppButton.text(
            label: context.l10n.groupForget,
            onPressed: () async {
              final result = await ref
                  .read(groupAccountProvider.notifier)
                  .forget(groupId);
              if (context.mounted && context.showOutcome(result)) {
                onForgotten?.call();
              }
            },
          ),
      ],
    );
  }
}
