import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/duas/domain/entities/dua.dart';
import 'package:flutter/material.dart';

/// Pill buttons for the four sections; wraps to a second line if needed.
class DuaCategoryChips extends StatelessWidget {
  const DuaCategoryChips({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final DuaCategory selected;
  final ValueChanged<DuaCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final c in DuaCategory.values)
          _Pill(
            label: c.label(l10n),
            selected: c == selected,
            onTap: () => onSelect(c),
          ),
      ],
    );
  }
}

extension DuaCategoryLabel on DuaCategory {
  String label(AppLocalizations l10n) => switch (this) {
    DuaCategory.ramadan => l10n.duasCategoryRamadan,
    DuaCategory.morningEvening => l10n.duasCategoryMorningEvening,
    DuaCategory.prayer => l10n.duasCategoryPrayer,
    DuaCategory.daily => l10n.duasCategoryDaily,
  };
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const shape = StadiumBorder();
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        shape: shape.copyWith(
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.outline,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Center(
                widthFactor: 1,
                child: AppText.label(
                  label,
                  color: selected ? AppColors.onPrimary : AppColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
