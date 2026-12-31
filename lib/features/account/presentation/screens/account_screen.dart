import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_message.dart';
import 'package:deensathi/core/widgets/app_page.dart';
import 'package:deensathi/core/widgets/app_sheet.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/features/account/presentation/controllers/account_deletion_controller.dart';
import 'package:deensathi/features/account/presentation/controllers/google_account_controller.dart';
import 'package:deensathi/features/account/presentation/widgets/google_account_card.dart';
import 'package:deensathi/features/account/presentation/widgets/tracker_sync_card.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_profile.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_account_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The online account: Google sign-in, tracker sync and deletion. Works while
/// the online features are switched off: people can always take their data
/// away.
class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppPage(
    title: context.l10n.accountTitle,
    children: [
      AsyncValueView(
        value: ref.watch(groupAccountProvider),
        onRetry: () => ref.invalidate(groupAccountProvider),
        data: (profile) => ref.watch(hasAccountProvider)
            ? _Account(profile: profile)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppCard(child: AppText(context.l10n.accountNone)),
                  const SizedBox(height: AppSpacing.md),
                  const GoogleAccountCard(),
                ],
              ),
      ),
    ],
  );
}

class _Account extends ConsumerWidget {
  const _Account({required this.profile});

  /// Null when the account has no name yet.
  final GroupProfile? profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final groups = profile?.groupIds.length ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (profile case final profile?) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.section(profile.displayName),
                AppText.label(
                  l10n.accountGroups(groups, context.digits(groups)),
                  color: AppColors.inkMuted,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        const GoogleAccountCard(),
        const TrackerSyncCard(),
        AppText(
          ref.watch(googleEmailProvider) == null
              ? l10n.accountAbout
              : l10n.accountAboutGoogle,
          color: AppColors.inkMuted,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton.danger(
          label: l10n.accountDelete,
          isLoading: ref.watch(accountDeletionProvider),
          onPressed: () => _delete(context, ref),
        ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    // Kept from here on: this widget is gone once the account is.
    final messenger = ScaffoldMessenger.of(context);
    final deletion = ref.read(accountDeletionProvider.notifier);
    final isBlocked = profile?.isBlocked ?? false;
    final confirmed = await confirmAction(
      context,
      title: l10n.accountDeleteTitle,
      body: l10n.accountDeleteBody,
      action: l10n.accountDelete,
      isDanger: true,
    );
    if (!confirmed) return;
    final result = await deletion.run();
    final text = result?.fold(
      onOk: (_) => l10n.accountDeleted,
      onErr: (f) => isBlocked && f.type == FailureType.forbidden
          ? l10n.accountDeleteBlocked
          : l10n.accountDeleteFailed,
    );
    if (text != null && messenger.mounted) messenger.showMessage(text);
  }
}
