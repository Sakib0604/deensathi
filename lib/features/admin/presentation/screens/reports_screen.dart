import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/admin/domain/entities/moderation.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/moderation_controllers.dart';
import 'package:deensathi/features/admin/presentation/widgets/admin_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Open reports, one card per person or group.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key, required this.onOpen});

  final void Function(ReportTarget) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AdminListPage(
    title: AdminText.reports,
    empty: AdminText.reportsEmpty,
    value: ref.watch(reportQueueProvider),
    onRefresh: () => ref.invalidate(reportQueueProvider),
    row: (c) => _CaseCard(reportCase: c, onTap: () => onOpen(c.target)),
  );
}

class _CaseCard extends StatelessWidget {
  const _CaseCard({required this.reportCase, required this.onTap});

  final ReportCase reportCase;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: Row(
      children: [
        Icon(
          reportCase.target.isMember
              ? Icons.person_outline_rounded
              : Icons.groups_outlined,
          color: AppColors.primary,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                reportCase.target.isMember
                    ? AdminText.aPerson
                    : AdminText.aGroup,
                weight: FontWeight.w600,
              ),
              AppText(
                [
                  for (final (reason, n) in reportCase.reasons)
                    AdminText.reasonCount(reason, n),
                ].join(', '),
              ),
              AppText.caption(
                AdminText.since(reportCase.since),
                color: AppColors.inkMuted,
              ),
            ],
          ),
        ),
        AdminBadge(
          AdminText.reportCount(reportCase.reports.length),
          isWarning: reportCase.reports.length > 1,
        ),
      ],
    ),
  );
}
