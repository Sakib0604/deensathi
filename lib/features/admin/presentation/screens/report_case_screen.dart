import 'package:deensathi/app/router/back_navigation.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_page.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/features/admin/domain/entities/moderation.dart';
import 'package:deensathi/features/admin/domain/entities/subject.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/moderation_controllers.dart';
import 'package:deensathi/features/admin/presentation/widgets/case_cards.dart';
import 'package:deensathi/features/admin/presentation/widgets/moderation_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One reported person or group: what was said, who it is, what to do.
class ReportCaseScreen extends ConsumerWidget {
  const ReportCaseScreen({
    super.key,
    required this.target,
    required this.onOpen,
  });

  final ReportTarget target;
  final void Function(Subject) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBusy = ref.watch(moderationControllerProvider);
    final queue = ref.watch(reportQueueProvider);
    // None left when somebody else closed them; the actions still work.
    final reportCase = queue.value
        ?.where((c) => c.target == target)
        .firstOrNull;
    final memberUid = target.memberUid;

    Future<void> close({required bool dismissed}) async {
      final closed = await ModerationActions(
        context,
        ref,
      ).close(reportCase!, dismissed: dismissed);
      if (closed && context.mounted) context.goBack();
    }

    return AppPage(
      title: target.isMember ? AdminText.aPerson : AdminText.aGroup,
      footer: [
        if (reportCase != null) ...[
          AppButton(
            label: AdminText.resolve,
            onPressed: isBusy ? null : () => close(dismissed: false),
          ),
          AppButton.secondary(
            label: AdminText.dismiss,
            onPressed: isBusy ? null : () => close(dismissed: true),
          ),
        ],
      ],
      children: [
        AsyncValueView(
          value: queue,
          onRetry: () => ref.invalidate(reportQueueProvider),
          data: (_) => _Reasons(reportCase: reportCase),
        ),
        const SizedBox(height: AppSpacing.md),
        if (memberUid != null) ...[
          AsyncValueView(
            value: ref.watch(moderatedUserProvider(memberUid)),
            onRetry: () => ref.invalidate(moderatedUserProvider(memberUid)),
            data: (user) => PersonCard(user: user),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        AsyncValueView(
          value: ref.watch(moderatedGroupProvider(target.groupId)),
          onRetry: () => ref.invalidate(moderatedGroupProvider(target.groupId)),
          data: (group) => GroupCard(
            group: group,
            reportedUid: memberUid,
            onOpenMember: (uid) => onOpen(PersonSubject(uid)),
          ),
        ),
      ],
    );
  }
}

class _Reasons extends StatelessWidget {
  const _Reasons({required this.reportCase});

  final ReportCase? reportCase;

  @override
  Widget build(BuildContext context) {
    final reportCase = this.reportCase;
    if (reportCase == null) {
      return const AppCard(child: AppText(AdminText.reportsEmpty));
    }
    return AppCard(
      tone: AppCardTone.accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText.section(
            AdminText.reportCount(reportCase.reports.length),
            color: AppColors.onAccentSoft,
          ),
          for (final (reason, n) in reportCase.reasons)
            AppText(
              AdminText.reasonCount(reason, n),
              color: AppColors.onAccentSoft,
            ),
          AppText.caption(
            AdminText.since(reportCase.since),
            color: AppColors.onAccentSoft,
          ),
        ],
      ),
    );
  }
}
