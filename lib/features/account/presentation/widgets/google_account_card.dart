import 'package:deensathi/core/auth/auth_providers.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_message.dart';
import 'package:deensathi/core/widgets/app_sheet.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/features/account/presentation/controllers/google_account_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The Google account on this phone, or the way to sign in with one.
class GoogleAccountCard extends ConsumerWidget {
  const GoogleAccountCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final email = ref.watch(googleEmailProvider);
    final canSignIn =
        ref.watch(featureFlagsProvider.select((f) => f.googleSignIn)) &&
        ref.watch(authRepositoryProvider).supportsGoogle;
    if (email == null && !canSignIn) return const SizedBox.shrink();
    final isBusy = ref.watch(googleAccountProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppText.section(
              email == null
                  ? l10n.accountGoogleTitle
                  : l10n.accountGoogleSignedIn,
            ),
            AppText.label(
              email ?? l10n.accountGoogleBody,
              color: AppColors.inkMuted,
            ),
            const SizedBox(height: AppSpacing.md),
            if (email == null)
              AppButton(
                label: l10n.accountGoogleButton,
                isLoading: isBusy,
                onPressed: () => _signIn(context, ref),
              )
            else
              AppButton.secondary(
                label: l10n.accountSignOut,
                isLoading: isBusy,
                onPressed: () => _signOut(context, ref),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _signIn(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    // Kept from here on: this card is rebuilt elsewhere once signed in.
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref.read(googleAccountProvider.notifier).signIn();
    if (result case Err(:final failure) when messenger.mounted) {
      switch (failure.type) {
        case FailureType.cancelled:
          break;
        case FailureType.conflict:
          messenger.showMessage(l10n.accountGoogleConflict);
        default:
          messenger.showMessage(l10n.accountGoogleFailed);
      }
    }
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final account = ref.read(googleAccountProvider.notifier);
    final confirmed = await confirmAction(
      context,
      title: l10n.accountSignOutTitle,
      body: l10n.accountSignOutBody,
      action: l10n.accountSignOut,
    );
    if (!confirmed) return;
    if (await account.signOut() is Err && messenger.mounted) {
      messenger.showMessage(l10n.accountSignOutFailed);
    }
  }
}
