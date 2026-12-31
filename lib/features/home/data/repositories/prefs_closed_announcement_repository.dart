import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/home/domain/repositories/closed_announcement_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrefsClosedAnnouncementRepository
    implements ClosedAnnouncementRepository {
  const PrefsClosedAnnouncementRepository(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const String _key = 'home.closed_announcement';
  static const Set<String> keys = {_key};

  @override
  Result<String?> read() {
    try {
      return Ok(_prefs.getString(_key));
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Closed read: $e'));
    }
  }

  @override
  Future<Result<void>> save(String id) async {
    try {
      await _prefs.setString(_key, id);
      return const Ok(null);
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Closed save: $e'));
    }
  }
}
