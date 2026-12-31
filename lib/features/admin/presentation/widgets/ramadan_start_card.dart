import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/choice_row.dart';
import 'package:deensathi/features/admin/domain/entities/prayer_draft.dart';
import 'package:deensathi/features/admin/presentation/prayer_draft_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The announced start of Ramadan; only read when [onEdit] is null.
class RamadanStartCard extends ConsumerWidget {
  const RamadanStartCard({super.key, required this.values, this.onEdit});

  final PrayerValues values;
  final ValueChanged<PrayerValues>? onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onEdit = this.onEdit;
    final choices = PrayerValues.ramadanChoices(ref.watch(todayProvider));
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppText.section(PrayerDraftText.ramadanTitle),
                if (onEdit == null)
                  AppText(PrayerDraftText.ramadan(values.ramadanStart))
                else
                  const AppText.caption(
                    PrayerDraftText.ramadanBody,
                    color: AppColors.inkMuted,
                  ),
              ],
            ),
          ),
          if (onEdit != null)
            for (final start in [null, ...choices])
              ChoiceRow(
                isSelected: values.ramadanStart == start,
                onTap: () => onEdit(values.withRamadanStart(start)),
                child: AppText(PrayerDraftText.ramadan(start)),
              ),
        ],
      ),
    );
  }
}
