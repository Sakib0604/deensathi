import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:flutter/material.dart';

/// A row in a settings-style card: label, optional value, chevron.
class AppNavRow extends StatelessWidget {
  const AppNavRow({
    super.key,
    required this.label,
    required this.onTap,
    this.value,
    this.isFirst = false,
  });

  final String label;
  final String? value;
  final VoidCallback onTap;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.listRow),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          decoration: BoxDecoration(
            border: isFirst
                ? null
                : const Border(top: BorderSide(color: AppColors.divider)),
          ),
          child: Row(
            children: [
              // Label left, value pushed right; both shrink if long.
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(child: AppText(label)),
                    if (value != null) ...[
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: AppText.label(
                          value!,
                          color: AppColors.inkMuted,
                          align: TextAlign.end,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.inkMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small grey heading above a group of rows.
class AppSectionLabel extends StatelessWidget {
  const AppSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
    child: AppText.label(text, color: AppColors.inkMuted),
  );
}
