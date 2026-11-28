import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

enum AppCardTone { plain, primary, soft, accent }

/// White bordered card, cobalt hero card, or soft tinted card.
/// Pass [onTap] to make the whole card tappable (with ripple and semantics).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.tone = AppCardTone.plain,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
  });

  final Widget child;
  final AppCardTone tone;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, border, radius) = switch (tone) {
      AppCardTone.plain => (
        AppColors.surface,
        AppColors.outline,
        AppRadius.cardAll,
      ),
      AppCardTone.primary => (AppColors.primary, null, AppRadius.heroAll),
      AppCardTone.soft => (AppColors.primarySoft, null, AppRadius.cardAll),
      AppCardTone.accent => (AppColors.accentSoft, null, AppRadius.cardAll),
    };

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: border == null ? BorderSide.none : BorderSide(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
