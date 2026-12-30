import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/push_controller.dart';
import 'package:deensathi/features/admin/presentation/push_text.dart';
import 'package:deensathi/features/admin/presentation/widgets/admin_page.dart';
import 'package:deensathi/features/admin/presentation/widgets/push_form.dart';
import 'package:deensathi/features/admin/presentation/widgets/push_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Messages to everybody's phone. One at a time: the owner queues it, the
/// job sends it.
class PushMessagesScreen extends ConsumerWidget {
  const PushMessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void refresh() => ref.invalidate(latestPushProvider);
    return AdminPage(
      title: AdminText.messages,
      onRefresh: refresh,
      children: [
        AsyncValueView(
          value: ref.watch(latestPushProvider),
          onRetry: refresh,
          data: (latest) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              const AppText(PushPageText.intro, color: AppColors.inkMuted),
              if (latest != null) PushStatus(request: latest),
              if (latest == null || !latest.isWaiting) const PushForm(),
            ],
          ),
        ),
      ],
    );
  }
}
