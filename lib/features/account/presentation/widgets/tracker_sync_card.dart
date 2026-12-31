import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_message.dart';
import 'package:deensathi/core/widgets/app_sheet.dart';
import 'package:deensathi/core/widgets/app_switch_row.dart';
import 'package:deensathi/features/account/presentation/controllers/google_account_controller.dart';
import 'package:deensathi/features/tracker/presentation/controllers/tracker_sync_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The tracker sync switch, for people signed in with Google. Off until they
/// choose it, and it says first what goes online. Someone who has it on can
/// switch it off even while the feature itself is off.
class TrackerSyncCard extends ConsumerWidget {
  const TrackerSyncCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final status = ref.watch(trackerSyncProvider);
    final isAvailable = ref.watch(
      featureFlagsProvider.select((f) => f.trackerSync),
    );
    final isOn = status != TrackerSyncStatus.off;
    if (ref.watch(googleEmailProvider) == null || !isAvailable && !isOn) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: AppSwitchRow(
          label: l10n.trackerSyncTitle,
          sub: switch (status) {
            TrackerSyncStatus.off => l10n.trackerSyncOff,
            _ when !isAvailable => l10n.trackerSyncPaused,
            TrackerSyncStatus.syncing => l10n.trackerSyncBusy,
            TrackerSyncStatus.synced => l10n.trackerSyncOn,
            TrackerSyncStatus.waiting => l10n.trackerSyncWaiting,
          },
          value: isOn,
          isFirst: true,
          onChanged: (on) => _set(context, ref, on: on),
        ),
      ),
    );
  }

  Future<void> _set(
    BuildContext context,
    WidgetRef ref, {
    required bool on,
  }) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final sync = ref.read(trackerSyncProvider.notifier);
    final confirmed = await confirmAction(
      context,
      title: on ? l10n.trackerSyncStartTitle : l10n.trackerSyncStopTitle,
      body: on ? l10n.trackerSyncStartBody : l10n.trackerSyncStopBody,
      action: on ? l10n.trackerSyncStart : l10n.trackerSyncStop,
      isDanger: !on,
    );
    if (!confirmed) return;
    final result = await (on ? sync.turnOn() : sync.turnOff());
    if (result is Err && messenger.mounted) {
      messenger.showMessage(l10n.trackerSyncFailed);
    }
  }
}
