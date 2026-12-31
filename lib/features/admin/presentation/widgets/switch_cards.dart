import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_segmented_tabs.dart';
import 'package:deensathi/core/widgets/app_switch_row.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/admin/domain/entities/feature_switch.dart';
import 'package:deensathi/features/admin/presentation/switches_text.dart';
import 'package:flutter/material.dart';

/// Group Khatm, given to a share of the people on each platform.
class GroupKhatmSwitch extends StatelessWidget {
  const GroupKhatmSwitch({super.key, required this.values, this.onEdit});

  final SwitchValues values;
  final ValueChanged<SwitchValues>? onEdit;

  @override
  Widget build(BuildContext context) {
    const f = FeatureSwitch.groupKhatm;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppText.section(SwitchesText.groupKhatmTitle),
          const AppText.caption(
            SwitchesText.groupKhatmBody,
            color: AppColors.inkMuted,
          ),
          for (final p in SwitchPlatform.values) ...[
            const SizedBox(height: AppSpacing.md),
            AppText.label(SwitchesText.platform(p)),
            const SizedBox(height: AppSpacing.xs),
            AppSegmentedTabs(
              labels: [
                for (final n in FeatureSwitch.steps) SwitchesText.percent(n),
              ],
              selected: FeatureSwitch.steps.indexOf(values.of(f, p)),
              onSelect: switch (onEdit) {
                final onEdit? => (i) => onEdit(
                  values.set(f, p, FeatureSwitch.steps[i]),
                ),
                null => null,
              },
            ),
          ],
        ],
      ),
    );
  }
}

/// The plain on/off switches of one platform.
class PlatformSwitches extends StatelessWidget {
  const PlatformSwitches({
    super.key,
    required this.platform,
    required this.values,
    this.onEdit,
  });

  final SwitchPlatform platform;
  final SwitchValues values;
  final ValueChanged<SwitchValues>? onEdit;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.only(top: AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: AppText.section(SwitchesText.platform(platform)),
        ),
        for (final f in FeatureSwitch.values)
          if (!f.isGradual && f.platforms.contains(platform))
            AppSwitchRow(
              label: SwitchesText.feature(f),
              sub: switch (f) {
                FeatureSwitch.getAndroidAppBanner => SwitchesText.bannerSub,
                FeatureSwitch.trackerSync => SwitchesText.trackerSyncSub,
                _ => SwitchesText.percent(values.of(f, platform)),
              },
              value: values.of(f, platform) > 0,
              isFirst: f == FeatureSwitch.values.first,
              onChanged: switch (onEdit) {
                final onEdit? => (on) => onEdit(
                  values.set(f, platform, on ? 100 : 0),
                ),
                null => null,
              },
            ),
      ],
    ),
  );
}
