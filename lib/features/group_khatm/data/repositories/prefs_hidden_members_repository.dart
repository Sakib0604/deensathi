import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/group_khatm/domain/repositories/hidden_members_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A list of user ids in shared_preferences.
class PrefsHiddenMembersRepository implements HiddenMembersRepository {
  const PrefsHiddenMembersRepository(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const String _key = 'groups.hidden_members';
  static const Set<String> keys = {_key};

  @override
  Result<Set<String>> read() {
    try {
      return Ok({...?_prefs.getStringList(_key)});
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Hidden read: $e'));
    }
  }

  @override
  Future<Result<void>> save(Set<String> uids) async {
    try {
      await _prefs.setStringList(_key, [...uids]);
      return const Ok(null);
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Hidden save: $e'));
    }
  }
}
