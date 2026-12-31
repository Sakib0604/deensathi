import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/admin/domain/entities/prayer_draft.dart';
import 'package:deensathi/features/admin/domain/entities/prayer_preview.dart';
import 'package:deensathi/features/admin/presentation/prayer_draft_text.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:flutter/material.dart';

/// The six times of a day with their corrections; only read when [onEdit]
/// is null.
class PrayerOffsetRows extends StatelessWidget {
  const PrayerOffsetRows({
    super.key,
    required this.districtId,
    required this.preview,
    required this.live,
    required this.shown,
    this.onEdit,
  });

  final String districtId;
  final PrayerPreview preview;
  final PrayerValues live;
  final PrayerValues shown;
  final ValueChanged<PrayerValues>? onEdit;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        for (final p in Prayer.values)
          _Row(
            name: PrayerDraftText.prayer(p),
            details: [
              PrayerDraftText.calculated(preview.at(p)),
              if (live.of(districtId, p) != shown.of(districtId, p))
                PrayerDraftText.wasLive(preview.at(p, live.of(districtId, p))),
            ],
            time: PrayerDraftText.clock(preview.at(p, shown.of(districtId, p))),
            minutes: shown.of(districtId, p),
            onChange: switch (onEdit) {
              final onEdit? => (n) => onEdit(shown.set(districtId, p, n)),
              null => null,
            },
          ),
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.name,
    required this.details,
    required this.time,
    required this.minutes,
    this.onChange,
  });

  final String name;
  final List<String> details;
  final String time;
  final int minutes;
  final ValueChanged<int>? onChange;

  @override
  Widget build(BuildContext context) {
    final onChange = this.onChange;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(name),
              AppText.title(time),
              for (final d in details)
                AppText.caption(d, color: AppColors.inkMuted),
            ],
          ),
        ),
        if (onChange != null)
          AppIconButton(
            icon: Icons.remove_rounded,
            semanticLabel: '$name: ${PrayerDraftText.earlier}',
            onPressed: minutes > -PrayerValues.maxMinutes
                ? () => onChange(minutes - 1)
                : null,
          ),
        SizedBox(
          width: AppSpacing.minTouchTarget,
          child: AppText.section(
            PrayerDraftText.minutes(minutes),
            align: TextAlign.center,
          ),
        ),
        if (onChange != null)
          AppIconButton(
            icon: Icons.add_rounded,
            semanticLabel: '$name: ${PrayerDraftText.later}',
            onPressed: minutes < PrayerValues.maxMinutes
                ? () => onChange(minutes + 1)
                : null,
          ),
      ],
    );
  }
}
