import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:flutter/material.dart';

/// A row in a settings-style card: label, explanation and a switch. The
/// whole row toggles it.
class AppSwitchRow extends StatelessWidget {
  const AppSwitchRow({
    super.key,
    required this.label,
    required this.sub,
    required this.value,
    required this.onChanged,
    this.isFirst = false,
  });

  final String label;
  final String sub;
  final bool value;

  /// Null shows the switch but doesn't let anyone move it.
  final ValueChanged<bool>? onChanged;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: switch (onChanged) {
          final onChanged? => () => onChanged(!value),
          null => null,
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.listRowTall),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            border: isFirst
                ? null
                : const Border(top: BorderSide(color: AppColors.divider)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(label),
                    AppText.caption(sub, color: AppColors.inkMuted),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Switch.adaptive(
                value: value,
                onChanged: onChanged,
                activeTrackColor: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
