import 'dart:convert';

import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/khatm/domain/repositories/khatm_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The reading log as `{"2027-02-09": 21, ...}` in shared_preferences.
/// Stays on the device (tracker-style data is private).
class PrefsKhatmRepository implements KhatmRepository {
  const PrefsKhatmRepository(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const String _log = 'khatm.log';
  static const Set<String> keys = {_log};

  @override
  Result<Map<DateTime, int>> readLog() {
    try {
      final raw = _prefs.getString(_log);
      if (raw == null) return const Ok({});
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final log = <DateTime, int>{};
      for (final entry in json.entries) {
        final date = DateTime.tryParse(entry.key);
        final pages = entry.value;
        if (date != null && pages is int && pages > 0) {
          log[DateTime(date.year, date.month, date.day)] = pages;
        }
      }
      return Ok(log);
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Khatm read: $e'));
    }
  }

  @override
  Future<Result<void>> saveLog(Map<DateTime, int> log) async {
    try {
      String key(DateTime d) =>
          '${d.year.toString().padLeft(4, '0')}-'
          '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';
      await _prefs.setString(
        _log,
        jsonEncode({
          for (final entry in log.entries)
            if (entry.value > 0) key(entry.key): entry.value,
        }),
      );
      return const Ok(null);
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Khatm save: $e'));
    }
  }
}
