import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_message.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/features/admin/data/admin_providers.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/staff_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shows [builder] to people whose role can moderate, and what to do to
/// everyone else. The database rules are the real lock; this explains it.
class StaffGate extends ConsumerWidget {
  const StaffGate({super.key, required this.builder});

  final Widget Function(Staff staff) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void signOut() => ref.read(staffAuthRepositoryProvider).signOut();
    void check() => ref.invalidate(staffProvider);
    final value = ref.watch(staffProvider);
    if (value.value case final staff? when staff.role?.canModerate ?? false) {
      return builder(staff);
    }
    return Scaffold(
      body: SafeArea(
        child: AsyncValueView(
          value: value,
          onRetry: check,
          data: (staff) => switch (staff) {
            null => _Notice(
              title: AdminText.appName,
              body: AdminText.signInBody,
              action: AdminText.signIn,
              onAction: () => _signIn(context, ref),
            ),
            Staff(role: null) => _Notice(
              title: AdminText.noRoleTitle,
              body: AdminText.noRoleBody(staff.label),
              action: AdminText.checkAgain,
              onAction: check,
              onSignOut: signOut,
            ),
            _ => _Notice(
              title: AdminText.nothingYetTitle,
              body: AdminText.nothingYetBody,
              action: AdminText.checkAgain,
              onAction: check,
              onSignOut: signOut,
            ),
          },
        ),
      ),
    );
  }

  static Future<void> _signIn(BuildContext context, WidgetRef ref) async {
    final result = await ref.read(staffAuthRepositoryProvider).signIn();
    if (result is Err && context.mounted) {
      ScaffoldMessenger.of(context).showMessage(AdminText.signInFailed);
    }
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.title,
    required this.body,
    required this.action,
    required this.onAction,
    this.onSignOut,
  });

  final String title;
  final String body;
  final String action;
  final VoidCallback onAction;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.formMaxWidth),
        child: Column(
          children: [
            AppText.headline(title, align: TextAlign.center),
            const SizedBox(height: AppSpacing.xs),
            AppText(body, color: AppColors.inkMuted, align: TextAlign.center),
            const SizedBox(height: AppSpacing.xl),
            AppButton(label: action, onPressed: onAction),
            if (onSignOut != null) ...[
              const SizedBox(height: AppSpacing.xs),
              AppButton.text(label: AdminText.signOut, onPressed: onSignOut),
            ],
          ],
        ),
      ),
    ),
  );
}
