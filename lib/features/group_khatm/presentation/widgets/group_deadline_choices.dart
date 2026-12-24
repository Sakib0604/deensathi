import 'package:deensathi/core/calendar/calendar_format.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/choice_row.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_input.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Radio rows for the deadlines that can be chosen today, each with its last
/// day. [current] adds "keep the current date" (null).
class GroupDeadlineChoices extends ConsumerWidget {
  const GroupDeadlineChoices({
    super.key,
    required this.selected,
    required this.onSelect,
    this.current,
  });

  final GroupDeadline? selected;
  final ValueChanged<GroupDeadline?> onSelect;
  final DateTime? current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final choices = <(GroupDeadline?, String, DateTime)>[
      if (current case final current?)
        (null, l10n.groupDeadlineKeep, GroupKhatm.lastDayBefore(current)),
      for (final MapEntry(key: deadline, value: end)
          in ref.watch(groupDeadlinesProvider).entries)
        (
          deadline,
          switch (deadline) {
            GroupDeadline.tenDays => l10n.groupDeadlineTen,
            GroupDeadline.twentyDays => l10n.groupDeadlineTwenty,
            GroupDeadline.withinRamadan => l10n.groupDeadlineRamadan,
          },
          GroupKhatm.lastDayBefore(end),
        ),
    ];
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (deadline, label, lastDay) in choices)
            GroupChoice(
              isSelected: selected == deadline,
              onTap: () => onSelect(deadline),
              label: label,
              sub: l10n.groupUntil(
                CalendarFormat.dayMonth(
                  lastDay,
                  l10n.localeName,
                  bangla: context.isBangla,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A radio row with an explanation under its label.
class GroupChoice extends StatelessWidget {
  const GroupChoice({
    super.key,
    required this.isSelected,
    required this.onTap,
    required this.label,
    required this.sub,
  });

  final bool isSelected;
  final VoidCallback onTap;
  final String label;
  final String sub;

  @override
  Widget build(BuildContext context) => ChoiceRow(
    isSelected: isSelected,
    onTap: onTap,
    minHeight: AppSizes.listRowTall,
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.xs,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppText(label, weight: FontWeight.w600),
        AppText.caption(sub, color: AppColors.inkMuted),
      ],
    ),
  );
}
