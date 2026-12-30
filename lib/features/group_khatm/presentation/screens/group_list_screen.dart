import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_nav_row.dart';
import 'package:deensathi/core/widgets/app_page.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/core/widgets/feature_off_view.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_profile.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_account_controller.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_card.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_name_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The user's groups. Before they have a name it only explains the feature:
/// nothing is read and no account is made.
class GroupListScreen extends ConsumerWidget {
  const GroupListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(featureFlagsProvider).groupKhatm) {
      return const FeatureOffView();
    }
    final l10n = context.l10n;
    final account = ref.watch(groupAccountProvider);
    final isBlocked = account.value?.isBlocked ?? false;
    return AppPage(
      title: l10n.moreGroupKhatm,
      subtitle: l10n.groupSubtitle,
      footer: [
        AppButton(
          label: l10n.groupNew,
          icon: Icons.add_rounded,
          onPressed: isBlocked ? null : () => context.push(RoutePaths.groupNew),
        ),
        AppButton.secondary(
          label: l10n.groupJoinWithCode,
          onPressed: isBlocked
              ? null
              : () => context.push(RoutePaths.groupJoin),
        ),
      ],
      children: [
        AsyncValueView(
          value: account,
          onRetry: () => ref.invalidate(groupAccountProvider),
          data: (profile) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              if (isBlocked)
                AppCard(
                  tone: AppCardTone.accent,
                  child: AppText(
                    l10n.groupBlocked,
                    color: AppColors.onAccentSoft,
                  ),
                ),
              for (final id in profile?.groupIds ?? const <String>[])
                GroupCard(key: ValueKey(id), groupId: id),
              if (profile == null || profile.groupIds.isEmpty) const _Intro(),
              const _PrivacyNote(),
              if (profile != null) _NameRow(profile),
            ],
          ),
        ),
      ],
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      spacing: AppSpacing.xs,
      children: [
        const Icon(
          Icons.groups_rounded,
          size: AppSizes.heroIconGlyph,
          color: AppColors.primary,
        ),
        AppText.section(context.l10n.groupEmptyTitle, align: TextAlign.center),
        AppText(
          context.l10n.groupEmptyBody,
          color: AppColors.inkMuted,
          align: TextAlign.center,
        ),
      ],
    ),
  );
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) => AppCard(
    tone: AppCardTone.soft,
    child: Row(
      children: [
        const Icon(Icons.shield_outlined, color: AppColors.primary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: AppText(context.l10n.groupPrivacy, color: AppColors.primary),
        ),
      ],
    ),
  );
}

class _NameRow extends StatelessWidget {
  const _NameRow(this.profile);

  final GroupProfile profile;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: AppNavRow(
      label: context.l10n.groupYourName,
      value: profile.displayName,
      isFirst: true,
      onTap: () => showGroupNameSheet(context, name: profile.displayName),
    ),
  );
}
