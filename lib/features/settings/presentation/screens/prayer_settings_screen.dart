import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/utils/bangla_digits.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_nav_row.dart';
import 'package:deensathi/core/widgets/app_segmented_tabs.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/choice_row.dart';
import 'package:deensathi/features/prayer_times/data/prayer_times_providers.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_calculation_settings.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_user_settings.dart';
import 'package:deensathi/features/prayer_times/presentation/prayer_labels.dart';
import 'package:deensathi/features/settings/presentation/widgets/prayer_labels_ext.dart';
import 'package:deensathi/features/settings/presentation/widgets/settings_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Method, Asr madhab and hand adjustments.
class PrayerSettingsScreen extends ConsumerWidget {
  const PrayerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final calc = ref.watch(prayerCalculationSettingsProvider);
    final user = ref.watch(prayerUserSettingsProvider);
    final notifier = ref.read(prayerUserSettingsProvider.notifier);
    final calibrated = ref.watch(districtCalibrationProvider).isNotEmpty;
    final district = ref.watch(selectedDistrictProvider);

    return SettingsScaffold(
      title: l10n.prayerSettingsTitle,
      children: [
        if (calibrated && district != null)
          AppCard(
            tone: AppCardTone.soft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.check_rounded, color: AppColors.primary),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: AppText(
                    l10n.prayerCalibrated(
                      district.name(bangla: context.isBangla),
                    ),
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
          ),
        AppSectionLabel(l10n.settingsMethod),
        AppCard(
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: AppRadius.cardAll,
            child: Column(
              children: [
                for (final method in CalculationMethodType.values)
                  ChoiceRow(
                    isSelected: calc.method == method,
                    onTap: () => notifier.setMethod(method),
                    minHeight: AppSizes.listRowTall,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppText(method.label(l10n), weight: FontWeight.w600),
                        AppText.caption(
                          method.hint(l10n),
                          color: AppColors.inkMuted,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        AppSectionLabel(l10n.settingsMadhab),
        AppSegmentedTabs(
          labels: [for (final m in AsrMadhab.values) m.label(l10n)],
          selected: calc.madhab.index,
          onSelect: (i) => notifier.setMadhab(AsrMadhab.values[i]),
        ),
        AppSectionLabel(l10n.prayerAdjustTitle),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, prayer) in PrayerUserSettings.adjustable.indexed)
                _Stepper(
                  prayer: prayer,
                  value: user.adjustmentFor(prayer),
                  isFirst: i == 0,
                  onChange: (delta) => notifier.adjust(prayer, delta),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        AppText.caption(l10n.prayerAdjustHint, color: AppColors.inkMuted),
      ],
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.prayer,
    required this.value,
    required this.isFirst,
    required this.onChange,
  });

  final Prayer prayer;
  final int value;
  final bool isFirst;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = prayer.label(l10n);
    final text = value > 0 ? '+$value' : '$value';
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.listRow),
      padding: const EdgeInsets.only(left: AppSpacing.md),
      decoration: BoxDecoration(
        border: isFirst
            ? null
            : const Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          Expanded(child: AppText(name)),
          IconButton(
            tooltip: l10n.prayerAdjustLess(name),
            onPressed: value > -PrayerUserSettings.maxAdjustment
                ? () => onChange(-1)
                : null,
            icon: const Icon(Icons.remove_rounded),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: AppSpacing.xxl),
            child: AppText(
              text.withDigits(bangla: context.isBangla),
              weight: FontWeight.w700,
              align: TextAlign.center,
            ),
          ),
          IconButton(
            tooltip: l10n.prayerAdjustMore(name),
            onPressed: value < PrayerUserSettings.maxAdjustment
                ? () => onChange(1)
                : null,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}
