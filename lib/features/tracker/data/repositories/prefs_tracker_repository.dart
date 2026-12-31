import 'dart:convert';

import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/utils/date_key.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_log.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_sync.dart';
import 'package:deensathi/features/tracker/domain/repositories/tracker_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The log as `{"2027-02-09": ["fast", "fajr"], ...}` in shared_preferences.
class PrefsTrackerRepository implements TrackerRepository {
  const PrefsTrackerRepository(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const String _log = 'tracker.log';
  static const String _sync = 'tracker.sync';
  static const Set<String> keys = {_log, _sync};

  @override
  Result<TrackerLog> readLog() {
    try {
      final raw = _prefs.getString(_log);
      if (raw == null) return const Ok(TrackerLog());
      return Ok(TrackerLog.of(_decode(jsonDecode(raw))));
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Tracker read: $e'));
    }
  }

  @override
  Future<Result<void>> saveLog(TrackerLog log) async {
    try {
      await _prefs.setString(_log, jsonEncode(_encode(log)));
      return const Ok(null);
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Tracker save: $e'));
    }
  }

  /// Nothing stored means sync was never switched on.
  @override
  Result<TrackerSync> readSync() {
    try {
      final raw = _prefs.getString(_sync);
      if (raw == null) return const Ok(TrackerSync());
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return Ok(
        TrackerSync(
          isOn: true,
          session: json['session'] as String?,
          changed: _decode(json['changed']),
        ),
      );
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Sync read: $e'));
    }
  }

  @override
  Future<Result<void>> saveSync(TrackerSync sync) async {
    try {
      await (sync.isOn
          ? _prefs.setString(
              _sync,
              jsonEncode({
                'session': sync.session,
                'changed': _encode(TrackerLog.of(sync.changed)),
              }),
            )
          : _prefs.remove(_sync));
      return const Ok(null);
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Sync save: $e'));
    }
  }

  static Map<String, List<String>> _encode(TrackerLog log) => {
    for (final MapEntry(key: date, value: items) in log.byDate.entries)
      if (items.isNotEmpty)
        DateKey.of(date): [
          for (final item in TrackerItem.values)
            if (items.contains(item)) item.id,
        ],
  };

  /// Unknown ids (from a newer version) and bad dates are skipped, not fatal.
  static Set<Tick> _decode(Object? json) => {
    for (final MapEntry(:key, value: ids)
        in (json! as Map<String, dynamic>).entries)
      if ((DateKey.parse(key), ids) case (final date?, final List<dynamic> ids))
        for (final id in ids)
          if (id is String)
            if (TrackerItem.fromId(id) case final item?) (date, item),
  };
}
