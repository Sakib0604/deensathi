import 'package:deensathi/app/config/app_config.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/features/admin/data/admin_providers.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/staff_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A main page of the panel: a title, "Refresh", "Sign out" and whose account
/// it is over a scrolling column, with optional buttons that stay at the
/// bottom.
class AdminPage extends ConsumerWidget {
  const AdminPage({
    super.key,
    required this.title,
    required this.onRefresh,
    required this.children,
    this.footer,
  });

  final String title;
  final VoidCallback onRefresh;
  final List<Widget> children;
  final Widget? footer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isProd = ref.watch(appConfigProvider).isProd;
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.columnMaxWidth),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    Row(
                      children: [
                        Expanded(child: AppText.headline(title)),
                        if (!isProd)
                          const AdminBadge(AdminText.staging, isWarning: true),
                        const SizedBox(width: AppSpacing.xs),
                        AppIconButton(
                          icon: Icons.refresh_rounded,
                          semanticLabel: AdminText.refresh,
                          onPressed: onRefresh,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        AppIconButton(
                          icon: Icons.logout_rounded,
                          semanticLabel: AdminText.signOut,
                          onPressed: () =>
                              ref.read(staffAuthRepositoryProvider).signOut(),
                        ),
                      ],
                    ),
                    const _SignedInAs(),
                    const SizedBox(height: AppSpacing.md),
                    ...children,
                  ],
                ),
              ),
              if (footer case final footer?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.xs,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: footer,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Whose account this is and what it may do: helpers often have several.
class _SignedInAs extends ConsumerWidget {
  const _SignedInAs();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(staffProvider).value;
    final role = staff?.role;
    if (staff == null || role == null) return const SizedBox.shrink();
    return AppText.caption(
      AdminText.signedInAs(staff.label, role),
      color: AppColors.inkMuted,
    );
  }
}

/// A main page that is a list of rows.
class AdminListPage<T> extends StatelessWidget {
  const AdminListPage({
    super.key,
    required this.title,
    required this.empty,
    required this.value,
    required this.onRefresh,
    required this.row,
  });

  final String title;
  final String empty;
  final AsyncValue<List<T>> value;
  final VoidCallback onRefresh;
  final Widget Function(T item) row;

  @override
  Widget build(BuildContext context) => AdminPage(
    title: title,
    onRefresh: onRefresh,
    children: [
      AsyncValueView(
        value: value,
        onRetry: onRefresh,
        data: (items) => items.isEmpty
            ? AppCard(child: AppText(empty))
            : Column(
                spacing: AppSpacing.sm,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [for (final item in items) row(item)],
              ),
      ),
    ],
  );
}

/// A small word in a tinted pill.
class AdminBadge extends StatelessWidget {
  const AdminBadge(this.text, {super.key, this.isWarning = false});

  final String text;
  final bool isWarning;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: isWarning ? AppColors.accentSoft : AppColors.primarySoft,
      borderRadius: AppRadius.inputAll,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      child: AppText.label(
        text,
        color: isWarning ? AppColors.onAccentSoft : AppColors.primary,
      ),
    ),
  );
}
