import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/group_khatm/data/group_khatm_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The members whose names are hidden on this phone.
class HiddenMembersController extends Notifier<Set<String>> {
  @override
  Set<String> build() => ref
      .watch(hiddenMembersRepositoryProvider)
      .read()
      .fold(onOk: (uids) => uids, onErr: (_) => const {});

  Future<Result<void>> hide(String uid) => _save({...state, uid});

  Future<Result<void>> show(String uid) => _save({...state}..remove(uid));

  Future<Result<void>> _save(Set<String> uids) async {
    final result = await ref.read(hiddenMembersRepositoryProvider).save(uids);
    if (result is Ok) state = uids;
    return result;
  }
}

final hiddenMembersProvider =
    NotifierProvider<HiddenMembersController, Set<String>>(
      HiddenMembersController.new,
    );
