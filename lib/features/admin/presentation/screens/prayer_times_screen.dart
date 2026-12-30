import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/features/admin/domain/entities/prayer_draft.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/prayer_draft_controller.dart';
import 'package:deensathi/features/admin/presentation/prayer_draft_text.dart';
import 'package:deensathi/features/admin/presentation/widgets/admin_page.dart';
import 'package:deensathi/features/admin/presentation/widgets/district_offsets_list.dart';
import 'package:deensathi/features/admin/presentation/widgets/prayer_draft_actions.dart';
import 'package:deensathi/features/admin/presentation/widgets/prayer_draft_status.dart';
import 'package:deensathi/features/admin/presentation/widgets/ramadan_start_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Corrections to the calculated prayer times. The owner drafts, somebody
/// else approves, the job publishes.
class PrayerTimesScreen extends ConsumerWidget {
  const PrayerTimesScreen({super.key, required this.me, required this.onOpen});

  final Staff me;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final edit = ref.watch(prayerDraftControllerProvider);
    final value = ref.watch(prayerBoardProvider);
    final board = value.value ?? const PrayerBoard();
    final edited = board.isWaiting || !value.hasValue ? null : edit.values;
    final hasChanges = edited != null && !board.current.isSameAs(edited);

    return AdminPage(
      title: AdminText.prayerTimes,
      onRefresh: () => ref.invalidate(prayerBoardProvider),
      footer: hasChanges
          ? Column(
              children: [
                AppButton(
                  label: PrayerDraftText.submit,
                  isLoading: edit.isBusy,
                  onPressed: () => PrayerDraftActions(
                    context,
                    ref,
                  ).submit(board.current, edited),
                ),
                AppButton.text(
                  label: PrayerDraftText.discard,
                  onPressed: edit.isBusy
                      ? null
                      : ref
                            .read(prayerDraftControllerProvider.notifier)
                            .discard,
                ),
              ],
            )
          : null,
      children: [
        AsyncValueView(
          value: value,
          onRetry: () => ref.invalidate(prayerBoardProvider),
          data: (board) {
            final shown = edited ?? board.shown;
            final canEdit =
                (me.role?.canEditPrayerTimes ?? false) &&
                !board.isWaiting &&
                !edit.isBusy;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                const AppText(PrayerDraftText.intro, color: AppColors.inkMuted),
                PrayerDraftStatus(board: board, me: me),
                RamadanStartCard(
                  values: shown,
                  onEdit: canEdit
                      ? ref.read(prayerDraftControllerProvider.notifier).edit
                      : null,
                ),
                DistrictOffsetsList(
                  live: board.current,
                  shown: shown,
                  onOpen: onOpen,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
