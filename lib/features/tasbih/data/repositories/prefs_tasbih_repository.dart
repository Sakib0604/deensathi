import 'dart:convert';

import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/utils/date_key.dart';
import 'package:deensathi/features/tasbih/domain/entities/tasbih_state.dart';
import 'package:deensathi/features/tasbih/domain/repositories/tasbih_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `{"date": "2027-02-09", "total": 45, "counts": {"subhanallah": 12}}`
/// in shared_preferences, on the device only.
class PrefsTasbihRepository implements TasbihRepository {
  const PrefsTasbihRepository(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static const String _key = 'tasbih.state';
  static const Set<String> keys = {_key};

  @override
  Result<TasbihState?> read() {
    try {
      final raw = _prefs.getString(_key);
      if (raw == null) return const Ok(null);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final date = DateKey.parse(json['date'] as String? ?? '');
      if (date == null) return const Ok(null);
      final counts = <Dhikr, int>{};
      final stored = json['counts'];
      if (stored is Map<String, dynamic>) {
        for (final entry in stored.entries) {
          final dhikr = Dhikr.fromId(entry.key);
          final count = entry.value;
          if (dhikr != null && count is int && count > 0) counts[dhikr] = count;
        }
      }
      final total = json['total'];
      return Ok(
        TasbihState(
          date: date,
          counts: counts,
          todayTotal: total is int && total > 0 ? total : 0,
        ),
      );
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Tasbih read: $e'));
    }
  }

  @override
  Future<Result<void>> save(TasbihState state) async {
    try {
      await _prefs.setString(
        _key,
        jsonEncode({
          'date': DateKey.of(state.date),
          'total': state.todayTotal,
          'counts': {
            for (final entry in state.counts.entries)
              if (entry.value > 0) entry.key.id: entry.value,
          },
        }),
      );
      return const Ok(null);
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Tasbih save: $e'));
    }
  }
}
