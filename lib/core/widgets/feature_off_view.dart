import 'package:deensathi/app/router/back_navigation.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shown when a deep link opens a feature that is switched off remotely.
/// The feature's local data is kept.
class FeatureOffView extends StatelessWidget {
  const FeatureOffView({super.key});

  @override
  Widget build(BuildContext context) {
    // A deep link may open this with nothing behind it to go back to.
    final canGoBack = GoRouter.maybeOf(context)?.canPop() ?? false;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (canGoBack)
                AppIconButton.back(
                  semanticLabel: context.l10n.back,
                  onPressed: context.goBack,
                ),
              Expanded(
                child: Center(
                  child: AppText(
                    context.l10n.featureOff,
                    color: AppColors.inkMuted,
                    align: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
