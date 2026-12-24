import 'package:deensathi/app/router/back_navigation.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/feature_off_view.dart';
import 'package:deensathi/features/qibla/domain/qibla.dart';
import 'package:deensathi/features/qibla/presentation/controllers/qibla_controller.dart';
import 'package:deensathi/features/qibla/presentation/widgets/qibla_compass.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Qibla from the chosen district. With a compass the dial turns with the
/// phone; without one (web, for now everywhere) north is at the top and
/// the angle is explained in words.
class QiblaScreen extends ConsumerWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(featureFlagsProvider.select((f) => f.qibla));
    if (!enabled) return const FeatureOffView();

    final l10n = context.l10n;
    final bangla = context.isBangla;
    final data = ref.watch(qiblaProvider);
    final heading = ref.watch(headingProvider).value;
    final padding = AppSpacing.screen(MediaQuery.sizeOf(context).width);
    if (data == null) return const SizedBox.shrink();
    final (:district, :qibla) = data;
    final degrees = '${qibla.bearing.round() % 360}'.withDigits(bangla: bangla);

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.formMaxWidth),
            child: ListView(
              padding: EdgeInsets.all(padding),
              children: [
                Row(
                  children: [
                    AppIconButton.back(
                      semanticLabel: l10n.back,
                      onPressed: context.goBack,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText.title(l10n.moreQibla),
                          AppText.caption(
                            l10n.qiblaFrom(district.name(bangla: bangla)),
                            color: AppColors.inkMuted,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (heading != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Center(
                    child: _FacingPill(qibla: qibla, heading: heading),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                QiblaCompass(
                  bearing: qibla.bearing,
                  heading: heading,
                  semanticLabel: l10n.qiblaCompassLabel(degrees),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _Stat(
                        label: l10n.qiblaAngle,
                        value: l10n.qiblaDegrees(degrees),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _Stat(
                        label: l10n.qiblaDirection,
                        value: qibla.point.label(l10n),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                AppText.caption(
                  l10n.qiblaDistance(
                    _thousands(
                      qibla.distanceKm.round(),
                    ).withDigits(bangla: bangla),
                  ),
                  color: AppColors.inkMuted,
                  align: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  tone: AppCardTone.accent,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.accentText,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: AppText.label(
                          heading == null
                              ? l10n.qiblaNoCompass(degrees)
                              : l10n.qiblaCalibrateTip,
                          color: AppColors.onAccentSoft,
                          weight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 5,236 (digits converted separately).
  static String _thousands(int n) => n.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
}

extension CompassPointLabel on CompassPoint {
  String label(AppLocalizations l10n) => switch (this) {
    CompassPoint.north => l10n.directionNorth,
    CompassPoint.northEast => l10n.directionNorthEast,
    CompassPoint.east => l10n.directionEast,
    CompassPoint.southEast => l10n.directionSouthEast,
    CompassPoint.south => l10n.directionSouth,
    CompassPoint.southWest => l10n.directionSouthWest,
    CompassPoint.west => l10n.directionWest,
    CompassPoint.northWest => l10n.directionNorthWest,
  };
}

/// "Facing the Qibla", or which way to turn.
class _FacingPill extends StatelessWidget {
  const _FacingPill({required this.qibla, required this.heading});

  final Qibla qibla;
  final double heading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final facing = qibla.isFacing(heading);
    final (icon, text) = facing
        ? (Icons.check_rounded, l10n.qiblaFacing)
        : qibla.relativeTo(heading) < 0
        ? (Icons.turn_left_rounded, l10n.qiblaTurnLeft)
        : (Icons.turn_right_rounded, l10n.qiblaTurnRight);
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSizes.listRow - 12),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: const ShapeDecoration(
          color: AppColors.primarySoft,
          shape: StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: AppText(
                text,
                color: AppColors.primary,
                weight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText.caption(label, color: AppColors.inkMuted),
          AppText.title(value),
        ],
      ),
    );
  }
}
