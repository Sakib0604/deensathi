import 'package:deensathi/core/calendar/calendar_format.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/feature_off_view.dart';
import 'package:deensathi/features/tracker/presentation/controllers/tracker_controller.dart';
import 'package:deensathi/features/tracker/presentation/controllers/tracker_sync_controller.dart';
import 'package:deensathi/features/tracker/presentation/widgets/tracker_checklist.dart';
import 'package:deensathi/features/tracker/presentation/widgets/tracker_day_strip.dart';
import 'package:deensathi/features/tracker/presentation/widgets/tracker_progress_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ramadan tracker tab: fast, five prayers, taraweeh and Quran reading per
/// day. Kept on the device only, unless the user switches sync on.
class TrackerScreen extends ConsumerWidget {
  const TrackerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(featureFlagsProvider.select((f) => f.tracker));
    if (!enabled) return const FeatureOffView();

    final state = ref.watch(trackerControllerProvider);
    final isSynced = ref.watch(
      trackerSyncProvider.select((s) => s != TrackerSyncStatus.off),
    );
    final controller = ref.read(trackerControllerProvider.notifier);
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
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: AppSpacing.sm,
                  children: [
                    AppText.headline(l10n.tabTracker),
                    AppText.label(
                      isSynced
                          ? l10n.trackerSyncedNote
                          : l10n.trackerPrivateNote,
                      color: AppColors.inkMuted,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (state.isRamadan) ...[
                  TrackerDayStrip(state: state, onSelect: controller.selectDay),
                  const SizedBox(height: AppSpacing.md),
                  TrackerProgressCard(state: state),
                  const SizedBox(height: AppSpacing.md),
                  TrackerChecklist(
                    checked: state.selectedItems,
                    onToggle: controller.toggle,
                  ),
                ] else
                  AppCard(
                    tone: AppCardTone.soft,
                    child: AppText(
                      l10n.trackerBeforeRamadan(
                        CalendarFormat.dayMonth(
                          state.period.start,
                          Localizations.localeOf(context).toString(),
                          bangla: context.isBangla,
                        ),
                      ),
                      color: AppColors.primary,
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
