import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/tasbih/domain/entities/tasbih_state.dart';
import 'package:flutter/material.dart';

/// Gold progress ring towards 33 around the cobalt count. It scales down
/// when the screen is short; taps are handled by the parent.
class TasbihCounter extends StatelessWidget {
  const TasbihCounter({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bangla = context.isBangla;
    final done = count >= TasbihState.target;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox.square(
        dimension: AppSizes.tasbihRing,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSizes.tasbihRingStroke / 2),
              child: SizedBox.expand(
                child: CircularProgressIndicator(
                  value: (count / TasbihState.target).clamp(0, 1),
                  strokeWidth: AppSizes.tasbihRingStroke,
                  strokeCap: StrokeCap.round,
                  color: AppColors.accent,
                  backgroundColor: AppColors.divider,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(
                AppSizes.tasbihRingStroke + AppSpacing.sm,
              ),
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText.countdown(
                        '$count'.withDigits(bangla: bangla),
                        color: AppColors.onPrimary,
                      ),
                      AppText.label(
                        done
                            ? l10n.tasbihDone
                            : l10n.tasbihOfTarget(
                                '${TasbihState.target}'.withDigits(
                                  bangla: bangla,
                                ),
                              ),
                        color: AppColors.onPrimaryMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
