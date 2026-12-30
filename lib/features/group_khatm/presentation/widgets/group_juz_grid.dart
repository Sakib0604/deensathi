import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:flutter/material.dart';

/// The 30 juz with who reads each: five per row, ten on wide screens.
class GroupJuzGrid extends StatelessWidget {
  const GroupJuzGrid({
    super.key,
    required this.group,
    required this.uid,
    required this.onTap,
  });

  final GroupKhatm group;
  final String uid;
  final ValueChanged<int> onTap;

  static ({Color fill, Color text, Color border}) _colors(JuzView view) =>
      switch (view) {
        JuzView.done => (
          fill: AppColors.accent,
          text: AppColors.ink,
          border: AppColors.accent,
        ),
        JuzView.mine => (
          fill: AppColors.primary,
          text: AppColors.onPrimary,
          border: AppColors.primary,
        ),
        JuzView.taken => (
          fill: AppColors.primarySoft,
          text: AppColors.primary,
          border: AppColors.primarySoft,
        ),
        JuzView.free => (
          fill: AppColors.surface,
          text: AppColors.inkMuted,
          border: AppColors.disabled,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            // Ten only when each cell is still big enough to tap.
            const wideRow = 10 * AppSpacing.minTouchTarget + 9 * AppSpacing.xs;
            final perRow = box.maxWidth >= wideRow ? 10 : 5;
            return Column(
              spacing: AppSpacing.xs,
              children: [
                for (
                  var first = 1;
                  first <= GroupKhatm.juzCount;
                  first += perRow
                )
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.xs,
                      children: [
                        for (var n = first; n < first + perRow; n++)
                          Expanded(child: _cell(context, n)),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xxs,
          children: [
            for (final (view, label) in [
              (JuzView.done, l10n.groupLegendDone),
              (JuzView.mine, l10n.groupLegendMine),
              (JuzView.taken, l10n.groupLegendTaken),
              (JuzView.free, l10n.groupLegendFree),
            ])
              _Legend(_colors(view), label),
          ],
        ),
      ],
    );
  }

  Widget _cell(BuildContext context, int number) {
    final l10n = context.l10n;
    final view = group.viewOf(number, uid);
    final reader = group.juz[number]?.uid;
    final name = switch (view) {
      JuzView.free => l10n.groupLegendFree,
      _ when reader == uid => l10n.groupMe,
      // Someone who read it and has left since.
      _ => group.members[reader]?.name ?? l10n.groupLegendDone,
    };
    return _Cell(
      number: context.digits(number),
      name: name.split(' ').first,
      isDone: view == JuzView.done,
      colors: _colors(view),
      semanticLabel: l10n.groupJuzLabel(
        context.digits(number),
        view == JuzView.done ? '$name, ${l10n.groupLegendDone}' : name,
      ),
      onTap: () => onTap(number),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.number,
    required this.name,
    required this.isDone,
    required this.colors,
    required this.semanticLabel,
    required this.onTap,
  });

  final String number;
  final String name;
  final bool isDone;
  final ({Color fill, Color text, Color border}) colors;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semanticLabel,
    excludeSemantics: true,
    onTap: onTap,
    child: Material(
      color: colors.fill,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.inputAll,
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.juzCell),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxs),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Not by colour alone: a read juz also has a tick.
                FittedBox(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText.section(number, color: colors.text),
                      if (isDone)
                        Icon(
                          Icons.check_rounded,
                          size: AppSpacing.md,
                          color: colors.text,
                        ),
                    ],
                  ),
                ),
                AppText.caption(name, color: colors.text, maxLines: 1),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Legend extends StatelessWidget {
  const _Legend(this.colors, this.label);

  final ({Color fill, Color text, Color border}) colors;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: AppSizes.bullet,
        height: AppSizes.bullet,
        decoration: BoxDecoration(
          color: colors.fill,
          borderRadius: BorderRadius.circular(AppSpacing.xxs - 1),
          border: Border.all(color: colors.border),
        ),
      ),
      const SizedBox(width: AppSpacing.xxs + 2),
      AppText.caption(label, color: AppColors.inkMuted),
    ],
  );
}
