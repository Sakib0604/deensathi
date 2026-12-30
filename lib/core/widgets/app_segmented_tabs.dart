import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:flutter/material.dart';

/// Pill-style segmented tabs on a soft track (Quran list, timetable).
class AppSegmentedTabs extends StatelessWidget {
  const AppSegmentedTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
    this.subtitles,
  });

  final List<String> labels;
  final List<String>? subtitles;
  final int selected;

  /// Null shows the choice but doesn't let anyone change it.
  final ValueChanged<int>? onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: const BoxDecoration(
        color: AppColors.divider,
        borderRadius: AppRadius.inputAll,
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                selected: i == selected,
                button: true,
                child: Material(
                  color: i == selected ? AppColors.surface : Colors.transparent,
                  borderRadius: AppRadius.inputAll,
                  child: InkWell(
                    borderRadius: AppRadius.inputAll,
                    onTap: onSelect == null ? null : () => onSelect!(i),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSpacing.minTouchTarget,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppText.label(
                            labels[i],
                            color: i == selected
                                ? AppColors.primary
                                : AppColors.inkMuted,
                          ),
                          if (subtitles != null)
                            AppText.caption(
                              subtitles![i],
                              color: i == selected
                                  ? AppColors.primary
                                  : AppColors.inkMuted,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
