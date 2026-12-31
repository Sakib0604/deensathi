import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/features/admin/domain/entities/prayer_draft.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/presentation/controllers/prayer_draft_controller.dart';
import 'package:deensathi/features/admin/presentation/prayer_draft_text.dart';
import 'package:deensathi/features/admin/presentation/widgets/admin_status_card.dart';
import 'package:deensathi/features/admin/presentation/widgets/prayer_draft_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the draft stands and what this person can do about it.
class PrayerDraftStatus extends ConsumerWidget {
  const PrayerDraftStatus({super.key, required this.board, required this.me});

  final PrayerBoard board;
  final Staff me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBusy = ref.watch(prayerDraftControllerProvider).isBusy;
    final actions = PrayerDraftActions(context, ref);
    final canEdit = me.role?.canEditPrayerTimes ?? false;
    final draft = board.draft;

    AdminStatusCard notice(
      String title, {
      List<String> lines = const [],
      List<(String, VoidCallback?)> buttons = const [],
    }) => AdminStatusCard(
      tone: AppCardTone.accent,
      title: title,
      lines: lines,
      buttons: buttons,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        ?switch (draft?.state) {
          DraftState.draft => notice(
            PrayerDraftText.waitingTitle,
            lines: [
              PrayerDraftActions.summary(board.current, draft!.values),
              draft.canBeReviewedBy(me)
                  ? PrayerDraftText.waitingReview
                  : PrayerDraftText.waitingOwn,
            ],
            buttons: [
              if (draft.canBeReviewedBy(me)) ...[
                (
                  PrayerDraftText.approve,
                  isBusy ? null : () => actions.approve(draft),
                ),
                (
                  PrayerDraftText.reject,
                  isBusy ? null : () => actions.reject(draft),
                ),
              ],
              if (canEdit)
                (
                  PrayerDraftText.withdraw,
                  isBusy ? null : () => actions.withdraw(draft),
                ),
            ],
          ),
          DraftState.approved => notice(
            PrayerDraftText.approvedTitle,
            lines: [
              PrayerDraftActions.summary(board.current, draft!.values),
              PrayerDraftText.approvedBody,
              if (canEdit) PrayerDraftText.approvedSooner,
            ],
            buttons: [
              if (canEdit) ...[
                (PrayerDraftText.publishNow, actions.openPublishing),
                (
                  PrayerDraftText.withdraw,
                  isBusy ? null : () => actions.withdraw(draft),
                ),
              ],
            ],
          ),
          DraftState.publishing => notice(
            PrayerDraftText.publishingTitle,
            lines: [PrayerDraftText.publishingBody],
          ),
          DraftState.rejected => notice(PrayerDraftText.rejectedTitle),
          DraftState.refused => notice(
            PrayerDraftText.refusedTitle,
            lines: [?draft!.refusal],
          ),
          DraftState.withdrawn || DraftState.published || null => null,
        },
        AdminStatusCard(
          lines: [
            switch (board.publishedAt) {
              final at? => PrayerDraftText.live(at),
              null => PrayerDraftText.neverPublished,
            },
          ],
          buttons: [
            if (board.previous case final previous?
                when canEdit &&
                    !board.isWaiting &&
                    !previous.isSameAs(board.current))
              (
                PrayerDraftText.goBack,
                isBusy
                    ? null
                    : () => ref
                          .read(prayerDraftControllerProvider.notifier)
                          .edit(previous),
              ),
          ],
        ),
      ],
    );
  }
}
