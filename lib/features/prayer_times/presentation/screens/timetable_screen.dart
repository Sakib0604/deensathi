import 'package:deensathi/app/router/back_navigation.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/features/prayer_times/presentation/controllers/timetable_controller.dart';
import 'package:deensathi/features/prayer_times/presentation/widgets/ashra_tabs.dart';
import 'package:deensathi/features/prayer_times/presentation/widgets/timetable_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 30-day Ramadan timetable for the chosen district.
class TimetableScreen extends ConsumerWidget {
  const TimetableScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(timetableControllerProvider);
    final controller = ref.read(timetableControllerProvider.notifier);
    final l10n = context.l10n;
    final bangla = context.isBangla;
    final padding = AppSpacing.screen(MediaQuery.sizeOf(context).width);

    return Scaffold(
      body: SafeArea(
        child: AsyncValueView(
          value: state,
          onRetry: controller.retry,
          data: (data) => Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.columnMaxWidth,
              ),
              child: ListView(
                padding: EdgeInsets.all(padding),
                children: [
                  Row(
                    children: [
                      AppIconButton.back(
                        semanticLabel: l10n.back,
                        onPressed: context.goBack,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText.title(
                              l10n.ramadanTimetableTitle(
                                '${data.hijriYear}'.withDigits(bangla: bangla),
                              ),
                            ),
                            if (data.district != null)
                              AppText.caption(
                                l10n.districtName(
                                  data.district!.name(bangla: bangla),
                                ),
                                color: AppColors.inkMuted,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AshraTabs(
                    selected: data.ashra,
                    onSelect: controller.selectAshra,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TimetableTable(rows: data.visibleRows),
                  const SizedBox(height: AppSpacing.md),
                  AppText.caption(
                    l10n.moonSightingNote,
                    color: AppColors.inkMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
