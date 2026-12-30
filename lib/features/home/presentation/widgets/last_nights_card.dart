import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/calendar/last_ten_nights.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Last 10 nights mode on Home: which night it is, the odd nights, and the
/// Laylatul Qadr dua.
class LastNightsCard extends ConsumerWidget {
  const LastNightsCard({super.key, required this.night});

  final int night;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final hasDuas = ref.watch(featureFlagsProvider.select((f) => f.duas));
    final number = '$night'.withDigits(bangla: context.isBangla);
    return AppCard(
      tone: AppCardTone.accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppText.label(l10n.lastNightsTitle, color: AppColors.accentText),
              if (LastTenNights.isOdd(night)) const _OddPill(),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          AppText.section(
            l10n.lastNightsTonight(number),
            color: AppColors.onAccentSoft,
          ),
          const SizedBox(height: AppSpacing.sm),
          _NightStrip(tonight: night),
          const SizedBox(height: AppSpacing.sm),
          AppText.caption(l10n.lastNightsHint, color: AppColors.onAccentSoft),
          if (hasDuas) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton.secondary(
              label: l10n.lastNightsDua,
              onPressed: () =>
                  context.push(RoutePaths.dua(RoutePaths.laylatulQadrDuaId)),
            ),
          ],
        ],
      ),
    );
  }
}

class _OddPill extends StatelessWidget {
  const _OddPill();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.accent,
        borderRadius: AppRadius.cardAll,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        child: AppText.caption(
          context.l10n.lastNightsOdd,
          color: AppColors.ink,
          weight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Nights 21–30; odd ones are gold, tonight is cobalt.
class _NightStrip extends StatelessWidget {
  const _NightStrip({required this.tonight});

  final int tonight;

  @override
  Widget build(BuildContext context) {
    final bangla = context.isBangla;
    return Row(
      children: [
        for (final night in LastTenNights.nights)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxs / 2,
              ),
              child: _NightCell(
                number: '$night'.withDigits(bangla: bangla),
                isTonight: night == tonight,
                isOdd: LastTenNights.isOdd(night),
              ),
            ),
          ),
      ],
    );
  }
}

class _NightCell extends StatelessWidget {
  const _NightCell({
    required this.number,
    required this.isTonight,
    required this.isOdd,
  });

  final String number;
  final bool isTonight;
  final bool isOdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = l10n.lastNightsNight(number);
    return Semantics(
      label: isOdd ? '$name, ${l10n.lastNightsOdd}' : name,
      selected: isTonight,
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSizes.nightCell),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isTonight
              ? AppColors.primary
              : isOdd
              ? AppColors.accent
              : AppColors.surface,
          borderRadius: AppRadius.inputAll,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: AppText.label(
            number,
            color: isTonight ? AppColors.onPrimary : AppColors.ink,
          ),
        ),
      ),
    );
  }
}
