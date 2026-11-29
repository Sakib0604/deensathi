import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// A tappable row with a radio mark, read by screen readers as one option
/// in a group.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.isSelected,
    required this.onTap,
    required this.child,
    this.minHeight = AppSizes.listRow,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.md),
  });

  final bool isSelected;
  final VoidCallback onTap;
  final Widget child;
  final double minHeight;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Material(
        color: isSelected ? AppColors.primarySoft : AppColors.surface,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding: padding,
              child: Row(
                children: [
                  Expanded(child: child),
                  const SizedBox(width: AppSpacing.sm),
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: isSelected ? AppColors.primary : AppColors.inkMuted,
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
