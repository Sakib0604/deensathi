import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/app_text_field.dart';
import 'package:deensathi/features/admin/domain/entities/prayer_draft.dart';
import 'package:deensathi/features/admin/presentation/prayer_draft_text.dart';
import 'package:deensathi/features/admin/presentation/widgets/admin_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Every district with its corrections; changed ones come first.
class DistrictOffsetsList extends ConsumerStatefulWidget {
  const DistrictOffsetsList({
    super.key,
    required this.live,
    required this.shown,
    required this.onOpen,
  });

  final PrayerValues live;
  final PrayerValues shown;
  final ValueChanged<String> onOpen;

  @override
  ConsumerState<DistrictOffsetsList> createState() =>
      _DistrictOffsetsListState();
}

class _DistrictOffsetsListState extends ConsumerState<DistrictOffsetsList> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final changes = widget.live.changesTo(widget.shown);
    final found = ref.watch(districtsProvider).search(_query, bangla: false);
    final rows = [
      ...found.where((d) => changes.containsKey(d.id)),
      ...found.where((d) => !changes.containsKey(d.id)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        const AppText.section(PrayerDraftText.districts),
        AppTextField.search(
          hint: PrayerDraftText.search,
          onChanged: (text) => setState(() => _query = text),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final d in rows)
                _DistrictRow(
                  key: ValueKey(d.id),
                  name: d.nameEn,
                  detail: switch (changes[d.id]) {
                    final list? => PrayerDraftText.changes(list),
                    null => PrayerDraftText.offsets(widget.shown.offsets[d.id]),
                  },
                  isChanged: changes.containsKey(d.id),
                  onTap: () => widget.onOpen(d.id),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DistrictRow extends StatelessWidget {
  const _DistrictRow({
    super.key,
    required this.name,
    required this.detail,
    required this.isChanged,
    required this.onTap,
  });

  final String name;
  final String detail;
  final bool isChanged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: AppSizes.listRowTall),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppText(name),
                AppText.caption(detail, color: AppColors.inkMuted),
              ],
            ),
          ),
          if (isChanged)
            const AdminBadge(PrayerDraftText.changed, isWarning: true),
          const Icon(Icons.chevron_right_rounded, color: AppColors.inkMuted),
        ],
      ),
    ),
  );
}
