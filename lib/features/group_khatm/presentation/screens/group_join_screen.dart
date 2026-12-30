import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/platform/app_clipboard.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_page.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/app_text_field.dart';
import 'package:deensathi/core/widgets/feature_off_view.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_input.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_join_controller.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_feedback.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_name_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class GroupJoinScreen extends ConsumerStatefulWidget {
  const GroupJoinScreen({super.key, this.code});

  /// From an invite link. Only filled in: joining stays the user's choice.
  final String? code;

  @override
  ConsumerState<GroupJoinScreen> createState() => _GroupJoinScreenState();
}

class _GroupJoinScreenState extends ConsumerState<GroupJoinScreen> {
  late final _code = TextEditingController(text: widget.code);
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final text = await AppClipboard.paste();
    if (!mounted) return;
    if (text == null) {
      context.showMessage(context.l10n.pasteFailed);
      return;
    }
    setState(() {
      _code.text = GroupInput.inviteCodeIn(text) ?? text;
      _error = null;
    });
  }

  Future<void> _join() async {
    // A mistyped code is refused before asking for a name.
    final code = GroupInput.inviteCodeIn(_code.text);
    if (code == null) {
      setState(() => _error = context.l10n.groupCodeWrong);
      return;
    }
    if (await ensureGroupProfile(context, ref) == null || !mounted) return;
    final result = await ref.read(groupJoinProvider.notifier).join(code);
    if (!mounted) return;
    switch (result) {
      case null:
        break;
      case Ok(value: final id):
        context.pushReplacement(RoutePaths.group(id));
      case Err(:final failure):
        setState(() => _error = context.groupJoinFailure(failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(featureFlagsProvider).groupKhatm) {
      return const FeatureOffView();
    }
    final l10n = context.l10n;
    final isJoining = ref.watch(groupJoinProvider);
    return AppPage(
      title: l10n.groupJoinTitle,
      footer: [
        AppButton(
          label: l10n.groupJoin,
          isLoading: isJoining,
          onPressed: _join,
        ),
      ],
      children: [
        AppText(l10n.groupJoinBody, color: AppColors.inkMuted),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: l10n.groupInviteCode,
          controller: _code,
          errorText: _error,
          enabled: !isJoining,
          monospace: true,
          // Codes are case-sensitive: no automatic capitals or spaces.
          keyboardType: TextInputType.visiblePassword,
          inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _join(),
        ),
        const SizedBox(height: AppSpacing.xs),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppButton.text(
            label: l10n.groupPaste,
            icon: Icons.content_paste_rounded,
            onPressed: isJoining ? null : _paste,
          ),
        ),
      ],
    );
  }
}
