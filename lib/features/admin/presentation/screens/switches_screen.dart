import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/features/admin/domain/entities/feature_switch.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/switches_controller.dart';
import 'package:deensathi/features/admin/presentation/switches_text.dart';
import 'package:deensathi/features/admin/presentation/widgets/admin_page.dart';
import 'package:deensathi/features/admin/presentation/widgets/switch_actions.dart';
import 'package:deensathi/features/admin/presentation/widgets/switch_cards.dart';
import 'package:deensathi/features/admin/presentation/widgets/switch_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Turns features on and off (owner only). Changes are queued here and
/// published by the job; only the emergency stop works at once.
class SwitchesScreen extends ConsumerWidget {
  const SwitchesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final edit = ref.watch(switchesControllerProvider);
    final value = ref.watch(switchBoardProvider);
    final board = value.value;
    // While a request waits, it is shown as it is: withdraw it to change it.
    final draft = board == null || board.isQueued ? null : edit.draft;
    final changes = draft == null
        ? const <SwitchChange>[]
        : board!.current.changesTo(draft);

    return AdminPage(
      title: AdminText.switches,
      onRefresh: () => ref.invalidate(switchBoardProvider),
      footer: changes.isEmpty
          ? null
          : Column(
              children: [
                AppButton(
                  label: SwitchesText.queue(changes.length),
                  isLoading: edit.isBusy,
                  onPressed: () =>
                      SwitchActions(context, ref).queue(draft!, changes),
                ),
                AppButton.text(
                  label: SwitchesText.discard,
                  onPressed: edit.isBusy
                      ? null
                      : ref.read(switchesControllerProvider.notifier).discard,
                ),
              ],
            ),
      children: [
        AsyncValueView(
          value: value,
          onRetry: () => ref.invalidate(switchBoardProvider),
          data: (board) {
            final shown = draft ?? board.shown;
            final onEdit = board.isQueued || edit.isBusy
                ? null
                : ref.read(switchesControllerProvider.notifier).edit;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                const AppText(SwitchesText.intro, color: AppColors.inkMuted),
                SwitchStatus(board: board),
                EmergencyCard(board: board),
                GroupKhatmSwitch(values: shown, onEdit: onEdit),
                for (final p in SwitchPlatform.values)
                  PlatformSwitches(platform: p, values: shown, onEdit: onEdit),
              ],
            );
          },
        ),
      ],
    );
  }
}
