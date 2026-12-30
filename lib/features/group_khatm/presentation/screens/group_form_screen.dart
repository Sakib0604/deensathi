import 'package:deensathi/app/router/back_navigation.dart';
import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/l10n/l10n_extension.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_nav_row.dart';
import 'package:deensathi/core/widgets/app_page.dart';
import 'package:deensathi/core/widgets/app_segmented_tabs.dart';
import 'package:deensathi/core/widgets/app_text_field.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/core/widgets/feature_off_view.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_input.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_limits.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_form_controller.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_providers.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_deadline_choices.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_feedback.dart';
import 'package:deensathi/features/group_khatm/presentation/widgets/group_name_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Creates a group, or changes the settings of the group [groupId].
class GroupFormScreen extends ConsumerWidget {
  const GroupFormScreen({super.key, this.groupId});

  final String? groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(featureFlagsProvider).groupKhatm) {
      return const FeatureOffView();
    }
    final id = groupId;
    if (id == null) return const _GroupForm();
    final group = ref.watch(groupProvider(id));
    // The form starts from the group, so it waits for it.
    if (group.value case final group?) return _GroupForm(group: group);
    return AppPage(
      title: context.l10n.groupSettings,
      children: [
        AsyncValueView(
          value: group,
          onRetry: () => ref.invalidate(groupProvider(id)),
          data: (_) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _GroupForm extends ConsumerStatefulWidget {
  const _GroupForm({this.group});

  final GroupKhatm? group;

  @override
  ConsumerState<_GroupForm> createState() => _GroupFormState();
}

class _GroupFormState extends ConsumerState<_GroupForm> {
  late final _name = TextEditingController(text: widget.group?.name);
  String? _nameError;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = GroupInput.groupName(_name.text);
    setState(
      () => _nameError = name == null
          ? context.l10n.groupNameInvalid(
              context.digits(GroupLimits.maxGroupName),
            )
          : null,
    );
    if (name == null) return;
    if (await ensureGroupProfile(context, ref) == null || !mounted) return;
    final result = await ref
        .read(groupFormProvider(widget.group?.id).notifier)
        .save(name);
    if (!mounted) return;
    switch (result) {
      case null:
        break;
      case Ok(value: final id) when widget.group == null:
        context.pushReplacement(RoutePaths.group(id));
      case Ok():
        context.goBack();
      case Err(:final failure):
        context.showMessage(context.groupFailure(failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final group = widget.group;
    final form = ref.watch(groupFormProvider(group?.id));
    final controller = ref.read(groupFormProvider(group?.id).notifier);
    final limits = [
      for (final n in GroupFormState.memberLimits)
        if (group == null || n >= group.lowestMaxMembers) n,
    ];
    return AppPage(
      title: group == null ? l10n.groupNew : l10n.groupSettings,
      footer: [
        AppButton(
          label: group == null ? l10n.groupCreate : l10n.save,
          isLoading: form.isSaving,
          onPressed: _save,
        ),
      ],
      children: [
        AppTextField(
          label: l10n.groupName,
          hint: l10n.groupNameHint,
          controller: _name,
          errorText: _nameError,
          enabled: !form.isSaving,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
        ),
        AppSectionLabel(l10n.groupSplitTitle),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              GroupChoice(
                isSelected: form.splitMode == SplitMode.choose,
                onTap: () => controller.setSplitMode(SplitMode.choose),
                label: l10n.groupSplitChoose,
                sub: l10n.groupSplitChooseSub,
              ),
              GroupChoice(
                isSelected: form.splitMode == SplitMode.even,
                onTap: () => controller.setSplitMode(SplitMode.even),
                label: l10n.groupSplitEven,
                sub: l10n.groupSplitEvenSub,
              ),
            ],
          ),
        ),
        AppSectionLabel(l10n.groupDeadlineTitle),
        GroupDeadlineChoices(
          selected: form.deadline,
          onSelect: controller.setDeadline,
          current: group?.deadline,
        ),
        AppSectionLabel(l10n.groupMaxMembers),
        AppSegmentedTabs(
          labels: [for (final n in limits) context.digits(n)],
          selected: limits.indexOf(form.maxMembers),
          onSelect: (i) => controller.setMaxMembers(limits[i]),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}
