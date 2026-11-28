import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/onboarding/presentation/controllers/onboarding_controller.dart';
import 'package:flutter/material.dart';

/// "Use current location" button, its result or problem, and the
/// "or search" divider above the district list.
class LocateMeSection extends StatelessWidget {
  const LocateMeSection({
    super.key,
    required this.isLocating,
    required this.foundDistrictName,
    required this.issue,
    required this.onLocate,
  });

  final bool isLocating;

  /// Name of the district GPS found, while it is still the selection.
  final String? foundDistrictName;
  final LocationIssue? issue;
  final VoidCallback onLocate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final found = foundDistrictName;
    final problem = issue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppButton.secondary(
          label: l10n.useCurrentLocation,
          icon: Icons.my_location_rounded,
          isLoading: isLocating,
          onPressed: onLocate,
        ),
        if (found != null) ...[
          const SizedBox(height: AppSpacing.xs),
          _Note(
            icon: Icons.check_circle_rounded,
            color: AppColors.primary,
            text: l10n.locationFound(found),
          ),
        ] else if (problem != null) ...[
          const SizedBox(height: AppSpacing.xs),
          _Note(
            icon: Icons.info_outline_rounded,
            color: AppColors.danger,
            text: _message(l10n, problem),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            const Expanded(child: Divider(color: AppColors.outline)),
            // Flexible so it wraps at large system text sizes.
            Flexible(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: AppText.caption(
                  l10n.orSearchDistrict,
                  color: AppColors.inkMuted,
                  align: TextAlign.center,
                ),
              ),
            ),
            const Expanded(child: Divider(color: AppColors.outline)),
          ],
        ),
      ],
    );
  }

  static String _message(AppLocalizations l10n, LocationIssue issue) =>
      switch (issue) {
        LocationIssue.permissionDenied => l10n.locationDenied,
        LocationIssue.serviceDisabled => l10n.locationDisabled,
        LocationIssue.outsideBangladesh => l10n.locationOutsideBangladesh,
        LocationIssue.failed => l10n.locationFailed,
      };
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: AppSpacing.lg, color: color),
          const SizedBox(width: AppSpacing.xs),
          Expanded(child: AppText.caption(text, color: color)),
        ],
      ),
    );
  }
}
