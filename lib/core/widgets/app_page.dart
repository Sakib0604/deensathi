import 'package:deensathi/app/router/back_navigation.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:flutter/material.dart';

/// An inner screen: back button, title and actions over a scrolling column,
/// with optional buttons that stay at the bottom.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.actions = const [],
    this.footer = const [],
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final List<Widget> children;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    final padding = AppSpacing.screen(MediaQuery.sizeOf(context).width);
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.columnMaxWidth,
            ),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.all(padding),
                    children: [
                      Row(
                        children: [
                          AppIconButton.back(
                            semanticLabel: context.l10n.back,
                            onPressed: context.goBack,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppText.title(title, maxLines: 2),
                                if (subtitle case final subtitle?)
                                  AppText.caption(
                                    subtitle,
                                    color: AppColors.inkMuted,
                                  ),
                              ],
                            ),
                          ),
                          for (final action in actions) ...[
                            const SizedBox(width: AppSpacing.xs),
                            action,
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ...children,
                    ],
                  ),
                ),
                if (footer.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      padding,
                      AppSpacing.xs,
                      padding,
                      padding,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppSpacing.sm,
                      children: footer,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
