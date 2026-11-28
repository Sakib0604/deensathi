import 'package:deensathi/core/calendar/calendar_format.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/utils/time_format.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/prayer_times/presentation/controllers/timetable_controller.dart';
import 'package:flutter/material.dart';

/// Ten rows: fast number, date + weekday, Sehri end, Iftar. Today stands out.
class TimetableTable extends StatelessWidget {
  const TimetableTable({super.key, required this.rows});

  final List<TimetableRow> rows;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _Line(
            background: AppColors.background,
            cells: [
              AppText.label(l10n.columnFast, color: AppColors.inkMuted),
              AppText.label(l10n.columnDate, color: AppColors.inkMuted),
              AppText.label(l10n.columnSehri, color: AppColors.inkMuted),
              AppText.label(l10n.iftar, color: AppColors.inkMuted),
            ],
          ),
          for (final row in rows) _RowLine(row: row),
        ],
      ),
    );
  }
}

class _RowLine extends StatelessWidget {
  const _RowLine({required this.row});

  final TimetableRow row;

  @override
  Widget build(BuildContext context) {
    final bangla = context.isBangla;
    final locale = Localizations.localeOf(context).toString();
    final color = row.isToday ? AppColors.primary : null;
    final weight = row.isToday ? FontWeight.w700 : null;
    return Semantics(
      label: row.isToday ? context.l10n.today : null,
      child: _Line(
        background: row.isToday ? AppColors.primarySoft : null,
        divider: true,
        cells: [
          AppText(
            '${row.day}'.withDigits(bangla: bangla),
            color: color,
            weight: FontWeight.w700,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppText(
                CalendarFormat.dayMonth(row.date, locale, bangla: bangla),
                color: color,
                weight: weight,
              ),
              AppText.caption(
                CalendarFormat.weekday(row.date, locale),
                color: AppColors.inkMuted,
              ),
            ],
          ),
          AppText(
            TimeFormat.clock(row.sehriEnd, bangla: bangla),
            color: color,
            weight: weight,
          ),
          AppText(
            TimeFormat.clock(row.iftar, bangla: bangla),
            color: color,
            weight: weight,
          ),
        ],
      ),
    );
  }
}

/// Four cells: narrow day column, flexible date, two right-aligned times.
class _Line extends StatelessWidget {
  const _Line({required this.cells, this.background, this.divider = false});

  final List<Widget> cells;
  final Color? background;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.listRow),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: background,
        border: divider
            ? const Border(top: BorderSide(color: AppColors.divider))
            : null,
      ),
      child: Row(
        children: [
          Expanded(flex: 2, child: cells[0]),
          Expanded(flex: 5, child: cells[1]),
          Expanded(
            flex: 3,
            child: Align(alignment: Alignment.centerRight, child: cells[2]),
          ),
          Expanded(
            flex: 3,
            child: Align(alignment: Alignment.centerRight, child: cells[3]),
          ),
        ],
      ),
    );
  }
}
