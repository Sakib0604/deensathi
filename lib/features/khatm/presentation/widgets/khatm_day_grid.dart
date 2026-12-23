import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/khatm/domain/entities/khatm_plan.dart';
import 'package:deensathi/features/khatm/presentation/controllers/khatm_controller.dart';
import 'package:flutter/material.dart';

/// Thirty cells, ten per row: done, today, fell short, to come.
class KhatmDayGrid extends StatelessWidget {
  const KhatmDayGrid({super.key, required this.state});

  final KhatmState state;

  static ({Color fill, Color? border}) _colors(KhatmDayStatus status) =>
      switch (status) {
        KhatmDayStatus.done => (fill: AppColors.primary, border: null),
        KhatmDayStatus.today => (fill: AppColors.accent, border: null),
        KhatmDayStatus.short => (
          fill: AppColors.accentSoft,
          border: AppColors.accent,
        ),
        KhatmDayStatus.upcoming => (
          fill: AppColors.divider,
          border: AppColors.outline,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bangla = context.isBangla;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppText.section(l10n.khatmThirtyDays),
          const SizedBox(height: AppSpacing.sm),
          GridView.count(
            crossAxisCount: 10,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.xs - 2,
            crossAxisSpacing: AppSpacing.xs - 2,
            childAspectRatio: 1.2,
            children: [
              for (var day = 1; day <= state.plan.days; day++)
                _Cell(
                  label: l10n.khatmFastNumber(
                    '$day'.withDigits(bangla: bangla),
                  ),
                  colors: _colors(state.plan.statusOf(day, today: state.today)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xxs,
            children: [
              _Legend(_colors(KhatmDayStatus.done), l10n.khatmLegendDone),
              _Legend(_colors(KhatmDayStatus.today), l10n.today),
              _Legend(_colors(KhatmDayStatus.short), l10n.khatmLegendShort),
              _Legend(
                _colors(KhatmDayStatus.upcoming),
                l10n.khatmLegendUpcoming,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.label, required this.colors});

  final String label;
  final ({Color fill, Color? border}) colors;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSizes.dayCell),
        decoration: BoxDecoration(
          color: colors.fill,
          borderRadius: BorderRadius.circular(AppSpacing.xxs + 1),
          border: colors.border == null
              ? null
              : Border.all(color: colors.border!),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.colors, this.label);

  final ({Color fill, Color? border}) colors;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppSizes.bullet,
          height: AppSizes.bullet,
          decoration: BoxDecoration(
            color: colors.fill,
            borderRadius: BorderRadius.circular(AppSpacing.xxs - 1),
            border: colors.border == null
                ? null
                : Border.all(color: colors.border!),
          ),
        ),
        const SizedBox(width: AppSpacing.xxs + 2),
        AppText.caption(label, color: AppColors.inkMuted),
      ],
    );
  }
}
