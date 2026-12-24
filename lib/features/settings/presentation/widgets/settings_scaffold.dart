import 'package:deensathi/app/router/back_navigation.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:flutter/material.dart';

/// Back button + title over a scrolling column (Settings pages).
class SettingsScaffold extends StatelessWidget {
  const SettingsScaffold({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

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
                    Expanded(child: AppText.title(title)),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
