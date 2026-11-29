import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/khatm/presentation/controllers/khatm_controller.dart';
import 'package:deensathi/features/khatm/presentation/widgets/khatm_progress_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The planner's summary on Home; hidden when the feature is switched off.
class KhatmHomeCard extends ConsumerWidget {
  const KhatmHomeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(featureFlagsProvider.select((f) => f.khatmPlanner))) {
      return const SizedBox.shrink();
    }
    final state = ref.watch(khatmControllerProvider);
    final l10n = context.l10n;
    String n(int v) => '$v'.withDigits(bangla: context.isBangla);
    final subtitle = state.isRamadan
        ? l10n.khatmHomeToday(n(state.todayTarget), n(state.plan.nextJuz))
        : l10n.khatmHomeBefore(n(state.plan.evenDailyTarget));

    return AppCard(
      onTap: () => context.push(RoutePaths.khatm),
      child: Row(
        children: [
          Container(
            width: AppSizes.rowIcon,
            height: AppSizes.rowIcon,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppText(l10n.khatmTitle, weight: FontWeight.w700),
                AppText.caption(subtitle, color: AppColors.inkMuted),
                const SizedBox(height: AppSpacing.xxs + 2),
                KhatmBar(plan: state.plan),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          const Icon(Icons.chevron_right_rounded, color: AppColors.inkMuted),
        ],
      ),
    );
  }
}
