import 'dart:convert';

import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/utils/date_key.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_log.dart';
import 'package:deensathi/features/tracker/domain/repositories/tracker_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The log as `{"2027-02-09": ["fast", "fajr"], ...}` in shared_preferences.
class PrefsTrackerRepository implements TrackerRepository {
  const PrefsTrackerRepository(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const String _log = 'tracker.log';
  static const Set<String> keys = {_log};

  @override
  Result<TrackerLog> readLog() {
    try {
      final raw = _prefs.getString(_log);
      if (raw == null) return const Ok(TrackerLog());
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final byDate = <DateTime, Set<TrackerItem>>{};
      for (final entry in json.entries) {
        final date = DateKey.parse(entry.key);
        final ids = entry.value;
        if (date == null || ids is! List) continue;
        // Unknown ids (from a newer version) are skipped, not fatal.
        final items = {
          for (final id in ids)
            if (id is String) ?TrackerItem.fromId(id),
        };
        if (items.isNotEmpty) byDate[date] = items;
      }
      return Ok(TrackerLog(byDate));
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Tracker read: $e'));
    }
  }

  @override
  Future<Result<void>> saveLog(TrackerLog log) async {
    try {
      await _prefs.setString(
        _log,
        jsonEncode({
          for (final entry in log.byDate.entries)
            if (entry.value.isNotEmpty)
              DateKey.of(entry.key): [
                for (final item in TrackerItem.values)
                  if (entry.value.contains(item)) item.id,
              ],
        }),
      );
      return const Ok(null);
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Tracker save: $e'));
    }
  }
}
