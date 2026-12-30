import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:flutter/material.dart';

/// Says how something stands, with buttons to act on it.
class AdminStatusCard extends StatelessWidget {
  const AdminStatusCard({
    super.key,
    required this.lines,
    this.title,
    this.tone = AppCardTone.plain,
    this.buttons = const [],
    this.isDanger = false,
  });

  final String? title;
  final List<String> lines;
  final AppCardTone tone;
  final List<(String, VoidCallback?)> buttons;

  /// The first button is a drastic one.
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final color = tone == AppCardTone.accent
        ? AppColors.onAccentSoft
        : AppColors.ink;
    return AppCard(
      tone: tone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          if (title case final title?) AppText.section(title, color: color),
          for (final line in lines) AppText(line, color: color),
          if (buttons.isNotEmpty)
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final (i, (label, onPressed)) in buttons.indexed)
                  AppButton(
                    label: label,
                    variant: isDanger && i == 0
                        ? AppButtonVariant.danger
                        : AppButtonVariant.secondary,
                    size: AppButtonSize.small,
                    expand: false,
                    onPressed: onPressed,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
