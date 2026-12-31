import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/features/admin/domain/entities/feature_switch.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/banner_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/banner_controller.dart';
import 'package:deensathi/features/admin/presentation/widgets/admin_page.dart';
import 'package:deensathi/features/admin/presentation/widgets/banner_form.dart';
import 'package:deensathi/features/admin/presentation/widgets/banner_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The message on everybody's Home: the owner queues it, the job publishes it.
class BannerScreen extends ConsumerWidget {
  const BannerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void refresh() => ref.invalidate(bannerBoardProvider);
    final today = ref.watch(todayProvider);
    return AdminPage(
      title: AdminText.banner,
      onRefresh: refresh,
      children: [
        AsyncValueView(
          value: ref.watch(bannerBoardProvider),
          onRetry: refresh,
          data: (board) {
            final shown = board.shownOn(today);
            final request = board.request;
            final isQueued = request?.state == RequestState.queued;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                const AppText(BannerText.intro, color: AppColors.inkMuted),
                if (request != null) BannerRequestStatus(request: request),
                BannerLiveCard(banner: shown, canRemove: !isQueued),
                if (!isQueued) BannerForm(replaces: !shown.isNone),
              ],
            );
          },
        ),
      ],
    );
  }
}
