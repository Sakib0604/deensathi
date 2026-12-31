import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_page.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/features/admin/domain/entities/prayer_draft.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/presentation/controllers/prayer_draft_controller.dart';
import 'package:deensathi/features/admin/presentation/prayer_draft_text.dart';
import 'package:deensathi/features/admin/presentation/widgets/prayer_offset_rows.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One district on one day: calculated, live and new times side by side, to
/// compare with the official table.
class DistrictTimesScreen extends ConsumerStatefulWidget {
  const DistrictTimesScreen({
    super.key,
    required this.me,
    required this.districtId,
  });

  final Staff me;
  final String districtId;

  @override
  ConsumerState<DistrictTimesScreen> createState() =>
      _DistrictTimesScreenState();
}

class _DistrictTimesScreenState extends ConsumerState<DistrictTimesScreen> {
  /// Null: the first day of Ramadan, where the tables start.
  DateTime? _chosen;

  @override
  Widget build(BuildContext context) {
    final id = widget.districtId;
    final district = ref.watch(districtsProvider).byId(id);
    if (district == null) {
      return AppPage(
        title: id,
        children: const [
          AppCard(child: AppText(PrayerDraftText.unknownDistrict)),
        ],
      );
    }
    final board = ref.watch(prayerBoardProvider);
    final edit = ref.watch(prayerDraftControllerProvider);
    final firstDay = PrayerValues.ramadanChoices(ref.watch(todayProvider)).last;
    final date =
        _chosen ??
        (edit.values ?? board.value?.shown)?.ramadanStart ??
        firstDay;
    void move(int days) => setState(
      () => _chosen = DateTime(date.year, date.month, date.day + days),
    );
    final day = (districtId: id, date: date);

    return AppPage(
      title: district.nameEn,
      subtitle: PrayerDraftText.bangladeshTime,
      children: [
        Row(
          children: [
            AppIconButton(
              icon: Icons.chevron_left_rounded,
              semanticLabel: PrayerDraftText.dayBefore,
              onPressed: () => move(-1),
            ),
            Expanded(
              child: AppText.section(
                PrayerDraftText.day(date),
                align: TextAlign.center,
              ),
            ),
            AppIconButton(
              icon: Icons.chevron_right_rounded,
              semanticLabel: PrayerDraftText.dayAfter,
              onPressed: () => move(1),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AsyncValueView(
          value: board,
          onRetry: () => ref.invalidate(prayerBoardProvider),
          data: (board) => AsyncValueView(
            value: ref.watch(prayerPreviewProvider(day)),
            onRetry: () => ref.invalidate(prayerPreviewProvider(day)),
            data: (preview) => preview == null
                ? const SizedBox.shrink()
                : PrayerOffsetRows(
                    districtId: id,
                    preview: preview,
                    live: board.current,
                    shown: board.isWaiting
                        ? board.shown
                        : edit.values ?? board.shown,
                    onEdit:
                        (widget.me.role?.canEditPrayerTimes ?? false) &&
                            !board.isWaiting &&
                            !edit.isBusy
                        ? ref.read(prayerDraftControllerProvider.notifier).edit
                        : null,
                  ),
          ),
        ),
      ],
    );
  }
}
