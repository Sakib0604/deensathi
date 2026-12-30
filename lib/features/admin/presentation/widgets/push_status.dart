import 'package:deensathi/core/constants/app_urls.dart';
import 'package:deensathi/core/platform/links/link_opener.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_message.dart';
import 'package:deensathi/features/admin/domain/entities/push_request.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/push_controller.dart';
import 'package:deensathi/features/admin/presentation/push_text.dart';
import 'package:deensathi/features/admin/presentation/widgets/admin_status_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The newest message and how far it got.
class PushStatus extends ConsumerWidget {
  const PushStatus({super.key, required this.request});

  final PushRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBusy = ref.watch(pushControllerProvider);
    final isQueued = request.state == PushState.queued;
    final needsAttention =
        request.isWaiting || request.state == PushState.failed;
    return AdminStatusCard(
      tone: needsAttention ? AppCardTone.accent : AppCardTone.plain,
      title: PushPageText.stateTitle(request.state),
      lines: [
        AdminText.date(request.at),
        PushPageText.summary(request.message),
        if (isQueued) PushPageText.queuedBody,
        if (request.state == PushState.sending) PushPageText.sendingBody,
        ?request.problem,
      ],
      buttons: [
        if (isQueued) ...[
          (
            PushPageText.withdraw,
            isBusy ? null : () => _withdraw(context, ref),
          ),
          (PushPageText.openSending, () => _openSending(context, ref)),
        ],
      ],
    );
  }

  static Future<void> _withdraw(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref.read(pushControllerProvider.notifier).withdraw();
    if (result == null || !messenger.mounted) return;
    messenger.showMessage(AdminText.outcome(result, AdminText.done));
  }

  static Future<void> _openSending(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final opened = await ref
        .read(linkOpenerProvider)
        .open(AppUrls.pushWorkflow);
    if (!opened && messenger.mounted) {
      messenger.showMessage(AdminText.linkFailed);
    }
  }
}
