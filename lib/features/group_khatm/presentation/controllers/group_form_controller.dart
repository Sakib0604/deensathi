import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/group_khatm/data/group_khatm_providers.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_input.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_settings.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_account_controller.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GroupFormState {
  const GroupFormState({
    this.splitMode = SplitMode.choose,
    this.deadline,
    this.maxMembers = 10,
    this.isSaving = false,
  });

  /// The member limits offered.
  static const List<int> memberLimits = [5, 10, 20, 30];

  final SplitMode splitMode;

  /// Null keeps the date the group already has (editing only).
  final GroupDeadline? deadline;
  final int maxMembers;
  final bool isSaving;

  GroupFormState copyWith({
    SplitMode? splitMode,
    GroupDeadline? Function()? deadline,
    int? maxMembers,
    bool? isSaving,
  }) => GroupFormState(
    splitMode: splitMode ?? this.splitMode,
    deadline: deadline == null ? this.deadline : deadline(),
    maxMembers: maxMembers ?? this.maxMembers,
    isSaving: isSaving ?? this.isSaving,
  );
}

/// The choices on the new-group screen, or on the settings screen of the
/// group [groupId]. The name stays in the text field until it is saved.
class GroupFormController extends Notifier<GroupFormState> {
  GroupFormController(this.groupId);

  final String? groupId;

  GroupKhatm? get _group =>
      groupId == null ? null : ref.read(groupProvider(groupId!)).value;

  @override
  GroupFormState build() {
    final group = _group;
    if (group != null) {
      return GroupFormState(
        splitMode: group.splitMode,
        maxMembers: group.maxMembers,
      );
    }
    final offered = ref.read(groupDeadlinesProvider);
    return GroupFormState(
      deadline: offered.containsKey(GroupDeadline.withinRamadan)
          ? GroupDeadline.withinRamadan
          : GroupDeadline.twentyDays,
    );
  }

  void setSplitMode(SplitMode mode) => state = state.copyWith(splitMode: mode);

  void setDeadline(GroupDeadline? deadline) =>
      state = state.copyWith(deadline: () => deadline);

  void setMaxMembers(int max) => state = state.copyWith(maxMembers: max);

  /// Creates or changes the group and returns its id; null when a save is
  /// already running. [name] must have passed `GroupInput.groupName`.
  Future<Result<String>?> save(String name) async {
    if (state.isSaving) return null;
    final group = _group;
    final profile = ref.read(groupAccountProvider).value;
    final deadline =
        ref.read(groupDeadlinesProvider)[state.deadline] ?? group?.deadline;
    if (profile == null || deadline == null) {
      return const Err(AppFailure(FailureType.unknown));
    }
    final settings = GroupSettings(
      name: name,
      splitMode: state.splitMode,
      deadline: deadline,
      maxMembers: state.maxMembers,
    );
    final repository = ref.read(groupKhatmRepositoryProvider);
    final account = ref.read(groupAccountProvider.notifier);
    state = state.copyWith(isSaving: true);

    final Result<String> result;
    if (group == null) {
      result = await repository.create(profile, settings);
      if (result case Ok(value: final id)) account.joined(id, owned: true);
    } else {
      result = (await repository.changeSettings(
        group,
        settings,
      )).fold(onOk: (_) => Ok(group.id), onErr: Err.new);
    }
    if (ref.mounted) state = state.copyWith(isSaving: false);
    return result;
  }
}

final groupFormProvider = NotifierProvider.autoDispose
    .family<GroupFormController, GroupFormState, String?>(
      GroupFormController.new,
    );
