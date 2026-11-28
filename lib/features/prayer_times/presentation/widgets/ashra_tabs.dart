import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:flutter/material.dart';

/// Three segments: days 1–10 (mercy), 11–20 (forgiveness), 21–30 (salvation).
class AshraTabs extends StatelessWidget {
  const AshraTabs({super.key, required this.selected, required this.onSelect});

  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bangla = context.isBangla;
    String n(int v) => '$v'.withDigits(bangla: bangla);
    final names = [l10n.ashraMercy, l10n.ashraForgiveness, l10n.ashraSalvation];
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: const BoxDecoration(
        color: AppColors.divider,
        borderRadius: AppRadius.inputAll,
      ),
      child: Row(
        children: [
          for (var i = 0; i < 3; i++)
            Expanded(
              child: Semantics(
                selected: i == selected,
                button: true,
                child: Material(
                  color: i == selected ? AppColors.surface : Colors.transparent,
                  borderRadius: AppRadius.inputAll,
                  child: InkWell(
                    borderRadius: AppRadius.inputAll,
                    onTap: () => onSelect(i),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSpacing.minTouchTarget,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppText.label(
                            l10n.ashraRange(n(i * 10 + 1), n(i * 10 + 10)),
                            color: i == selected
                                ? AppColors.primary
                                : AppColors.inkMuted,
                          ),
                          AppText.caption(
                            names[i],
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
