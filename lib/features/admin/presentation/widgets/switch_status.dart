import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/admin/domain/entities/feature_switch.dart';
import 'package:deensathi/features/admin/presentation/controllers/switches_controller.dart';
import 'package:deensathi/features/admin/presentation/switches_text.dart';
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
      return _Card(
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
        if (request?.state == RequestState.refused)
          _Card(
            tone: AppCardTone.accent,
            title: SwitchesText.refusedTitle,
            lines: [?request?.refusal],
          ),
        _Card(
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
    return _Card(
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

class _Card extends StatelessWidget {
  const _Card({
    required this.lines,
    this.title,
    this.tone = AppCardTone.plain,
    this.buttons = const [],
    this.isDanger = false,
  });

  final String? title;
  final List<String> lines;
  final AppCardTone tone;
  final List<(String, VoidCallback?)> buttons;

  /// The first button is a drastic one.
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final color = tone == AppCardTone.accent
        ? AppColors.onAccentSoft
        : AppColors.ink;
    return AppCard(
      tone: tone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          if (title case final title?) AppText.section(title, color: color),
          for (final line in lines) AppText(line, color: color),
          if (buttons.isNotEmpty)
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final (i, (label, onPressed)) in buttons.indexed)
                  AppButton(
                    label: label,
                    variant: isDanger && i == 0
                        ? AppButtonVariant.danger
                        : AppButtonVariant.secondary,
                    size: AppButtonSize.small,
                    expand: false,
                    onPressed: onPressed,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
