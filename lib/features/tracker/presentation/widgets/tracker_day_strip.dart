import 'package:deensathi/core/calendar/calendar_format.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/tracker/presentation/controllers/tracker_controller.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The 30 Ramadan days, seven to a screen width, scrolled to the selected
/// day's week. Days after today can't be chosen.
class TrackerDayStrip extends StatefulWidget {
  const TrackerDayStrip({
    super.key,
    required this.state,
    required this.onSelect,
  });

  final TrackerState state;
  final ValueChanged<int> onSelect;

  static const int perScreen = 7;
  static const double gap = AppSpacing.xs - 2;

  @override
  State<TrackerDayStrip> createState() => _TrackerDayStripState();
}

class _TrackerDayStripState extends State<TrackerDayStrip> {
  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  ScrollController _controllerFor(double cellWidth) {
    // Start at the week (of seven) holding the selected day.
    final week =
        ((widget.state.selectedDay ?? 1) - 1) ~/ TrackerDayStrip.perScreen;
    return _scroll ??= ScrollController(
      initialScrollOffset:
          week * TrackerDayStrip.perScreen * (cellWidth + TrackerDayStrip.gap),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final locale = Localizations.localeOf(context).toString();
    final bangla = context.isBangla;
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) {
        const gaps = TrackerDayStrip.gap * (TrackerDayStrip.perScreen - 1);
        final cellWidth =
            (constraints.maxWidth - gaps) / TrackerDayStrip.perScreen;
        return SizedBox(
          // Grows with the system text size so the two lines still fit.
          height: MediaQuery.textScalerOf(context).scale(AppSizes.dayChip),
          child: ListView.separated(
            controller: _controllerFor(cellWidth),
            scrollDirection: Axis.horizontal,
            itemCount: state.period.dates.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: TrackerDayStrip.gap),
            itemBuilder: (context, index) {
              final day = index + 1;
              final date = state.period.dateOfDay(day);
              final weekday = CalendarFormat.weekday(date, locale);
              return SizedBox(
                width: cellWidth,
                child: _DayChip(
                  weekday: DateFormat('E', locale).format(date),
                  number: '$day'.withDigits(bangla: bangla),
                  semanticLabel: l10n.trackerDayCell(
                    weekday,
                    '$day'.withDigits(bangla: bangla),
                  ),
                  selected: day == state.selectedDay,
                  enabled: state.canSelect(day),
                  onTap: () => widget.onSelect(day),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.weekday,
    required this.number,
    required this.semanticLabel,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String weekday;
  final String number;
  final String semanticLabel;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? AppColors.onPrimary
        : enabled
        ? AppColors.inkMuted
        : AppColors.disabled;
    return Semantics(
      label: semanticLabel,
      button: true,
      selected: selected,
      enabled: enabled,
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.inputAll,
          side: selected
              ? BorderSide.none
              : const BorderSide(color: AppColors.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AppText.caption(weekday, color: foreground),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AppText.section(number, color: foreground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
