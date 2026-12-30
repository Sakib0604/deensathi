import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/moderation_controllers.dart';
import 'package:deensathi/features/admin/presentation/controllers/staff_controller.dart';
import 'package:deensathi/features/admin/presentation/widgets/admin_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Who did what and when (owner only).
class AuditScreen extends ConsumerWidget {
  const AuditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(staffProvider).value;
    return AdminListPage(
      title: AdminText.audit,
      empty: AdminText.auditEmpty,
      value: ref.watch(auditLogProvider),
      onRefresh: () => ref.invalidate(auditLogProvider),
      row: (entry) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(AdminText.action(entry.action), weight: FontWeight.w600),
            AppText.caption(
              entry.detail ?? entry.targetId,
              color: AppColors.inkMuted,
            ),
            AppText.caption(
              '${AdminText.actor(entry, me)} · ${AdminText.date(entry.at)}',
              color: AppColors.inkMuted,
            ),
          ],
        ),
      ),
    );
  }
}
