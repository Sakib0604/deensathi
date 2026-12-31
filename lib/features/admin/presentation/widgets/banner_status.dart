import 'package:deensathi/core/constants/app_urls.dart';
import 'package:deensathi/core/platform/links/link_opener.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_message.dart';
import 'package:deensathi/core/widgets/app_sheet.dart';
import 'package:deensathi/features/admin/domain/entities/feature_switch.dart';
import 'package:deensathi/features/admin/domain/entities/home_banner.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/banner_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/banner_controller.dart';
import 'package:deensathi/features/admin/presentation/switches_text.dart';
import 'package:deensathi/features/admin/presentation/widgets/admin_status_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The newest request, while there is something to say about it.
class BannerRequestStatus extends ConsumerWidget {
  const BannerRequestStatus({super.key, required this.request});

  final BannerRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = BannerText.stateTitle(request.state);
    if (title == null) return const SizedBox.shrink();
    final isBusy = ref.watch(bannerControllerProvider);
    final isQueued = request.state == RequestState.queued;
    return AdminStatusCard(
      tone: AppCardTone.accent,
      title: title,
      lines: [
        ...BannerText.lines(request.banner),
        if (isQueued) SwitchesText.queuedBody,
        if (request.state == RequestState.publishing)
          SwitchesText.publishingBody,
        ?request.refusal,
      ],
      buttons: [
        if (isQueued) ...[
          (SwitchesText.publishNow, () => _openPublishing(context, ref)),
          (
            SwitchesText.withdraw,
            isBusy ? null : () => _withdraw(context, ref),
          ),
        ],
      ],
    );
  }

  static Future<void> _withdraw(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref.read(bannerControllerProvider.notifier).withdraw();
    if (result == null || !messenger.mounted) return;
    messenger.showMessage(AdminText.outcome(result, AdminText.done));
  }

  static Future<void> _openPublishing(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final opened = await ref
        .read(linkOpenerProvider)
        .open(AppUrls.publishWorkflow);
    if (!opened && messenger.mounted) {
      messenger.showMessage(AdminText.linkFailed);
    }
  }
}

/// What people see now.
class BannerLiveCard extends ConsumerWidget {
  const BannerLiveCard({
    super.key,
    required this.banner,
    required this.canRemove,
  });

  final HomeBanner banner;
  final bool canRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBusy = ref.watch(bannerControllerProvider);
    return AdminStatusCard(
      title: BannerText.nowTitle,
      lines: banner.isNone
          ? const [BannerText.nowNone]
          : BannerText.lines(banner),
      buttons: [
        if (!banner.isNone && canRemove)
          (BannerText.remove, isBusy ? null : () => _remove(context, ref)),
      ],
    );
  }

  static Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await confirmAction(
      context,
      title: BannerText.removeTitle,
      body: BannerText.removeBody,
      action: BannerText.remove,
    );
    if (!confirmed || !messenger.mounted) return;
    final result = await ref
        .read(bannerControllerProvider.notifier)
        .queue(HomeBanner.none);
    if (result == null || !messenger.mounted) return;
    messenger.showMessage(AdminText.outcome(result, AdminText.done));
  }
}
