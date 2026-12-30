import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/features/admin/domain/entities/feature_switch.dart';
import 'package:deensathi/features/admin/presentation/controllers/switches_controller.dart';
import 'package:deensathi/features/admin/presentation/switches_text.dart';
import 'package:deensathi/features/admin/presentation/widgets/admin_status_card.dart';
import 'package:deensathi/features/admin/presentation/widgets/switch_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What is live, and what is waiting or was refused.
class SwitchStatus extends ConsumerWidget {
  const SwitchStatus({super.key, required this.board});

  final SwitchBoard board;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBusy = ref.watch(switchesControllerProvider).isBusy;
    final actions = SwitchActions(context, ref);
    final request = board.request;
    final previous = board.previous;
    if (board.isQueued) {
      return AdminStatusCard(
        tone: AppCardTone.accent,
        title: SwitchesText.queuedTitle,
        lines: [
          for (final c in board.current.changesTo(request!.values))
            SwitchesText.change(c),
          SwitchesText.queuedBody,
        ],
        buttons: [
          (SwitchesText.publishNow, actions.openPublishing),
          (SwitchesText.withdraw, isBusy ? null : actions.withdraw),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        if (request?.state == RequestState.publishing)
          const AdminStatusCard(
            tone: AppCardTone.accent,
            title: SwitchesText.publishingTitle,
            lines: [SwitchesText.publishingBody],
          ),
        if (request?.state == RequestState.refused)
          AdminStatusCard(
            tone: AppCardTone.accent,
            title: SwitchesText.refusedTitle,
            lines: [?request?.refusal],
          ),
        AdminStatusCard(
          lines: [
            switch (board.publishedAt) {
              final at? => SwitchesText.live(at),
              null => SwitchesText.neverPublished,
            },
          ],
          buttons: [
            if (previous != null &&
                board.current.changesTo(previous).isNotEmpty)
              (
                SwitchesText.goBack,
                isBusy
                    ? null
                    : () => ref
                          .read(switchesControllerProvider.notifier)
                          .edit(previous),
              ),
          ],
        ),
      ],
    );
  }
}

/// Stops everything online without waiting for the job.
class EmergencyCard extends ConsumerWidget {
  const EmergencyCard({super.key, required this.board});

  final SwitchBoard board;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBusy = ref.watch(switchesControllerProvider).isBusy;
    final actions = SwitchActions(context, ref);
    final isOff = board.isOnlineOff;
    return AdminStatusCard(
      tone: isOff ?? false ? AppCardTone.accent : AppCardTone.plain,
      title: SwitchesText.onlineTitle,
      lines: [
        switch (isOff) {
          null => SwitchesText.onlineUnknown,
          true => SwitchesText.onlineStopped,
          false => SwitchesText.onlineRunning,
        },
        if (board.isAppBehind) SwitchesText.onlineBehind,
      ],
      isDanger: isOff == false,
      buttons: [
        if (isOff != null)
          (
            isOff ? SwitchesText.allow : SwitchesText.stop,
            isBusy ? null : () => actions.setOnlineOff(isOff: !isOff),
          ),
        if (board.isAppBehind)
          (SwitchesText.publishNow, actions.openPublishing),
      ],
    );
  }
}
