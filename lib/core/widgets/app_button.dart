import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

enum AppButtonVariant { primary, secondary, text, accent, danger }

enum AppButtonSize { regular, small }

/// The app's only button for actions.
///
/// * `onPressed: null` disables it.
/// * `isLoading: true` shows a spinner and ignores taps.
/// * `expand: true` (default) fills the available width.
///
/// ```dart
/// AppButton(label: l10n.retry, onPressed: controller.retry)
/// AppButton.secondary(label: 'কোড দিয়ে যোগ দিন', onPressed: ...)
/// ```
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.regular,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  });

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.regular,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.small,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  }) : variant = AppButtonVariant.text;

  const AppButton.danger({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.regular,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  }) : variant = AppButtonVariant.danger;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool expand;

  ({Color fg, Color bg, Color? border}) get _colors {
    return switch (variant) {
      AppButtonVariant.primary => (
        fg: AppColors.onPrimary,
        bg: AppColors.primary,
        border: null,
      ),
      AppButtonVariant.secondary => (
        fg: AppColors.primary,
        bg: AppColors.surface,
        border: AppColors.primary,
      ),
      AppButtonVariant.text => (
        fg: AppColors.primary,
        bg: Colors.transparent,
        border: null,
      ),
      AppButtonVariant.accent => (
        fg: AppColors.ink,
        bg: AppColors.accent,
        border: null,
      ),
      AppButtonVariant.danger => (
        fg: AppColors.danger,
        bg: AppColors.surface,
        border: AppColors.danger,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors;
    final height = size == AppButtonSize.regular
        ? 54.0
        : AppSpacing.minTouchTarget;
    final enabled = onPressed != null && !isLoading;

    final Widget content = isLoading
        ? SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: c.fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: AppSpacing.xs),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
          );

    final button = TextButton(
      onPressed: enabled ? onPressed : null,
      style: TextButton.styleFrom(
        foregroundColor: c.fg,
        backgroundColor: c.bg,
        disabledForegroundColor: isLoading ? c.fg : AppColors.inkMuted,
        disabledBackgroundColor: isLoading
            ? c.bg
            : (variant == AppButtonVariant.text
                  ? Colors.transparent
                  : AppColors.divider),
        side: c.border == null
            ? null
            : BorderSide(color: c.border!, width: 1.5),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.inputAll),
        textStyle: AppTextStyles.button,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        minimumSize: Size(AppSpacing.minTouchTarget, height),
      ),
      child: content,
    );

    return SizedBox(
      width: expand ? double.infinity : null,
      height: height,
      child: button,
    );
  }
}

/// Round icon button (back, close, more). [semanticLabel] is required because
/// an icon alone tells a screen reader nothing.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
  });

  /// The round back button used at the top of every inner screen.
  const AppIconButton.back({
    super.key,
    required this.semanticLabel,
    required this.onPressed,
  }) : icon = Icons.arrow_back_ios_new_rounded;

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: semanticLabel,
      icon: Icon(icon, size: 20, color: AppColors.ink),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(AppSpacing.minTouchTarget),
        backgroundColor: AppColors.surface,
        side: const BorderSide(color: AppColors.outline),
        shape: const CircleBorder(),
      ),
    );
  }
}
