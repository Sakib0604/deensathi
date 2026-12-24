import 'package:deensathi/app/router/back_navigation.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/theme/app_text_styles.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/feature_off_view.dart';
import 'package:deensathi/features/tasbih/domain/entities/tasbih_state.dart';
import 'package:deensathi/features/tasbih/presentation/controllers/tasbih_controller.dart';
import 'package:deensathi/features/tasbih/presentation/widgets/tasbih_counter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Digital tasbih: tap anywhere in the middle to count, with a light
/// vibration; 33 per dhikr, and today's total.
class TasbihScreen extends ConsumerWidget {
  const TasbihScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(featureFlagsProvider.select((f) => f.tasbih));
    if (!enabled) return const FeatureOffView();

    final view = ref.watch(tasbihControllerProvider);
    final controller = ref.read(tasbihControllerProvider.notifier);
    final l10n = context.l10n;
    final bangla = context.isBangla;
    String n(int v) => '$v'.withDigits(bangla: bangla);
    final padding = AppSpacing.screen(MediaQuery.sizeOf(context).width);

    void count() {
      HapticFeedback.lightImpact();
      controller.tap();
    }

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.formMaxWidth),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.all(padding),
                  sliver: SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            AppIconButton.back(
                              semanticLabel: l10n.back,
                              onPressed: context.goBack,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(child: AppText.title(l10n.moreTasbih)),
                            AppIconButton(
                              icon: Icons.restart_alt_rounded,
                              semanticLabel: l10n.tasbihReset,
                              onPressed: view.count == 0
                                  ? null
                                  : controller.reset,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _DhikrTabs(
                          selected: view.selected,
                          onSelect: controller.select,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ExcludeSemantics(
                          child: AppArabicText(
                            view.selected.arabic,
                            fontSize: AppTextStyles.arabicDhikrSize,
                            color: AppColors.primary,
                            align: TextAlign.center,
                          ),
                        ),
                        AppText.label(
                          view.selected.meaning(l10n),
                          color: AppColors.inkMuted,
                          align: TextAlign.center,
                        ),
                        Expanded(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: AppSizes.progressRing,
                            ),
                            child: Semantics(
                              button: true,
                              label: l10n.tasbihTapLabel(
                                view.selected.label(l10n),
                                n(view.count),
                              ),
                              excludeSemantics: true,
                              onTap: count,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: count,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.md,
                                  ),
                                  child: TasbihCounter(count: view.count),
                                ),
                              ),
                            ),
                          ),
                        ),
                        AppText.label(
                          l10n.tasbihHint,
                          color: AppColors.inkMuted,
                          align: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppCard(
                          child: Row(
                            children: [
                              Expanded(
                                child: AppText(
                                  l10n.tasbihTodayTotal,
                                  color: AppColors.inkMuted,
                                ),
                              ),
                              AppText.title(
                                l10n.tasbihTimes(n(view.counter.todayTotal)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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

extension DhikrText on Dhikr {
  String label(AppLocalizations l10n) => switch (this) {
    Dhikr.subhanallah => l10n.tasbihSubhanallah,
    Dhikr.alhamdulillah => l10n.tasbihAlhamdulillah,
    Dhikr.allahuAkbar => l10n.tasbihAllahuAkbar,
  };

  String meaning(AppLocalizations l10n) => switch (this) {
    Dhikr.subhanallah => l10n.tasbihSubhanallahMeaning,
    Dhikr.alhamdulillah => l10n.tasbihAlhamdulillahMeaning,
    Dhikr.allahuAkbar => l10n.tasbihAllahuAkbarMeaning,
  };
}

class _DhikrTabs extends StatelessWidget {
  const _DhikrTabs({required this.selected, required this.onSelect});

  final Dhikr selected;
  final ValueChanged<Dhikr> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        for (final (i, dhikr) in Dhikr.values.indexed) ...[
          if (i > 0) const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Semantics(
              button: true,
              selected: dhikr == selected,
              child: Material(
                color: dhikr == selected
                    ? AppColors.primary
                    : AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: AppRadius.inputAll,
                  side: BorderSide(
                    color: dhikr == selected
                        ? AppColors.primary
                        : AppColors.outline,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onSelect(dhikr),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSpacing.minTouchTarget,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xxs),
                      child: Center(
                        child: AppText.label(
                          dhikr.label(l10n),
                          align: TextAlign.center,
                          color: dhikr == selected
                              ? AppColors.onPrimary
                              : AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
