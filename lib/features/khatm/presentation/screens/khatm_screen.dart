import 'package:deensathi/app/router/back_navigation.dart';
import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/feature_off_view.dart';
import 'package:deensathi/features/khatm/presentation/controllers/khatm_controller.dart';
import 'package:deensathi/features/khatm/presentation/widgets/khatm_day_grid.dart';
import 'package:deensathi/features/khatm/presentation/widgets/khatm_progress_card.dart';
import 'package:deensathi/features/khatm/presentation/widgets/khatm_today_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class KhatmScreen extends ConsumerWidget {
  const KhatmScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flags = ref.watch(featureFlagsProvider);
    if (!flags.khatmPlanner) return const FeatureOffView();

    final state = ref.watch(khatmControllerProvider);
    final controller = ref.read(khatmControllerProvider.notifier);
    final l10n = context.l10n;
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
                      semanticLabel: l10n.back,
                      onPressed: context.goBack,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText.title(l10n.khatmTitle),
                          AppText.caption(
                            l10n.khatmGoalOnce,
                            color: AppColors.inkMuted,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (state.isRamadan)
                  KhatmTodayCard(
                    state: state,
                    onAdd: controller.addPage,
                    onRemove: controller.removePage,
                    onRead: () =>
                        context.push(RoutePaths.quranPage(state.plan.nextPage)),
                  )
                else
                  AppCard(
                    tone: AppCardTone.soft,
                    child: AppText(
                      l10n.khatmBeforeRamadan(
                        '${state.plan.evenDailyTarget}'.withDigits(
                          bangla: context.isBangla,
                        ),
                      ),
                      color: AppColors.primary,
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                KhatmProgressCard(state: state),
                if (flags.groupKhatm) ...[
                  const SizedBox(height: AppSpacing.md),
                  // TODO(week4): open the Group Khatm list.
                  AppCard(
                    tone: AppCardTone.soft,
                    onTap: () {},
                    child: Row(
                      children: [
                        Expanded(
                          child: AppText(
                            l10n.khatmGroupLink,
                            color: AppColors.primary,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                KhatmDayGrid(state: state),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
