import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_log.dart';
import 'package:flutter/material.dart';

/// The eight daily items as check rows.
class TrackerChecklist extends StatelessWidget {
  const TrackerChecklist({
    super.key,
    required this.checked,
    required this.onToggle,
  });

  final Set<TrackerItem> checked;
  final ValueChanged<TrackerItem> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, item) in TrackerItem.values.indexed)
            _CheckRow(
              label: item.label(l10n),
              checked: checked.contains(item),
              isFirst: i == 0,
              onTap: () => onToggle(item),
            ),
        ],
      ),
    );
  }
}

extension TrackerItemLabel on TrackerItem {
  String label(AppLocalizations l10n) => switch (this) {
    TrackerItem.fast => l10n.trackerFast,
    TrackerItem.fajr => l10n.prayerFajr,
    TrackerItem.dhuhr => l10n.prayerDhuhr,
    TrackerItem.asr => l10n.prayerAsr,
    TrackerItem.maghrib => l10n.prayerMaghrib,
    TrackerItem.isha => l10n.prayerIsha,
    TrackerItem.taraweeh => l10n.trackerTaraweeh,
    TrackerItem.quran => l10n.trackerQuran,
  };
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.label,
    required this.checked,
    required this.isFirst,
    required this.onTap,
  });

  final String label;
  final bool checked;
  final bool isFirst;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSizes.listRow),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          decoration: BoxDecoration(
            border: isFirst
                ? null
                : const Border(top: BorderSide(color: AppColors.divider)),
          ),
          child: Row(
            children: [
              Checkbox(
                value: checked,
                onChanged: (_) => onTap(),
                activeColor: AppColors.primary,
                checkColor: AppColors.onPrimary,
                side: const BorderSide(color: AppColors.inkMuted, width: 2),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(
                    Radius.circular(AppSpacing.xs - 1),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xxs),
              Expanded(child: AppText(label)),
            ],
          ),
        ),
      ),
    );
  }
}
