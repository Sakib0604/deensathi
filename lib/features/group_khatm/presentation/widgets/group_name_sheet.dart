import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_sheet.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/app_text_field.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_input.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_limits.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_profile.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_account_controller.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The user's profile, asking for a name first if they don't have one yet.
/// Null when they closed the sheet or it couldn't be loaded.
Future<GroupProfile?> ensureGroupProfile(
  BuildContext context,
  WidgetRef ref,
) async {
  try {
    final known = await ref.read(groupAccountProvider.future);
    if (known != null || !context.mounted) return known;
  } on AppFailure catch (failure) {
    if (context.mounted) {
      context.showMessage(context.groupFailure(failure));
      ref.invalidate(groupAccountProvider);
    }
    return null;
  }
  await showGroupNameSheet(context);
  return context.mounted ? ref.read(groupAccountProvider).value : null;
}

Future<void> showGroupNameSheet(BuildContext context, {String name = ''}) =>
    showAppSheet<void>(
      context,
      title: context.l10n.groupNameSheetTitle,
      builder: (_) => _NameForm(initialName: name),
    );

class _NameForm extends ConsumerStatefulWidget {
  const _NameForm({required this.initialName});

  final String initialName;

  @override
  ConsumerState<_NameForm> createState() => _NameFormState();
}

class _NameFormState extends ConsumerState<_NameForm> {
  late final _name = TextEditingController(text: widget.initialName);
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final name = GroupInput.displayName(_name.text);
    if (name == null) {
      setState(
        () => _error = context.l10n.groupNameInvalid(
          context.digits(GroupLimits.maxDisplayName),
        ),
      );
      return;
    }
    setState(() {
      _isSaving = true;
      _error = null;
    });
    final result = await ref.read(groupAccountProvider.notifier).saveName(name);
    if (!mounted) return;
    switch (result) {
      case Ok():
        Navigator.of(context).pop();
      case Err(:final failure):
        setState(() {
          _isSaving = false;
          _error = context.groupFailure(failure);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: l10n.groupDisplayName,
          hint: l10n.groupDisplayNameHint,
          helper: l10n.groupDisplayNameHelper,
          errorText: _error,
          controller: _name,
          autofocus: true,
          enabled: !_isSaving,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: AppSpacing.md),
        AppText.caption(l10n.groupPhoneOnly, color: AppColors.inkMuted),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: l10n.groupContinue,
          isLoading: _isSaving,
          onPressed: _save,
        ),
      ],
    );
  }
}
