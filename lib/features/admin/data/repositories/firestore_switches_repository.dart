import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/document_store.dart';
import 'package:deensathi/core/firestore/firebase_failure.dart';
import 'package:deensathi/features/admin/data/audit_writes.dart';
import 'package:deensathi/features/admin/domain/entities/audit_entry.dart';
import 'package:deensathi/features/admin/domain/entities/feature_switch.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/repositories/switches_repository.dart';

/// The same documents as `jobs/` (PublishSwitches.java).
class FirestoreSwitchesRepository implements SwitchesRepository {
  const FirestoreSwitchesRepository(this._store);

  final DocumentStore _store;

  static const String _request = 'admin/switches';
  static const String _live = 'admin/switchesLive';
  static const String _flags = 'config/flags';

  /// What audit entries call them.
  static const String _switches = 'switches';
  static const String _online = 'online';

  @override
  Future<Result<SwitchBoard>> board() async {
    try {
      final [request, live, flags] = await Future.wait([
        _store.get(_request),
        _store.get(_live),
        _store.get(_flags),
      ]);
      return Ok(
        SwitchBoard(
          live: _values(live?['values']),
          previous: _values(live?['previous']),
          publishedAt: switch (live?['at']) {
            final DateTime at => at,
            _ => null,
          },
          isOnlineOffInApp: live?['emergencyOff'] == true,
          isOnlineOff: flags == null
              ? null
              : flags[FlagKeys.emergencyOnlineOff] == true,
          request: _readRequest(request),
        ),
      );
    } on Object catch (e) {
      return Err(firebaseFailure(e));
    }
  }

  static SwitchValues? _values(Object? json) =>
      json is Map ? SwitchValues.fromJson(json) : null;

  static SwitchRequest? _readRequest(Map<String, Object?>? d) {
    if (d case {'state': final String state, 'at': final DateTime at}) {
      final known = RequestState.values.asNameMap()[state];
      if (known == null) return null;
      return SwitchRequest(
        values: SwitchValues.fromJson(d['values']),
        state: known,
        at: at,
        refusal: d['refusal'] is String ? d['refusal']! as String : null,
      );
    }
    return null;
  }

  @override
  Future<Result<void>> queue(Staff by, SwitchValues values) => _commit([
    DocCreate(_request, {
      'values': values.toJson(),
      'state': RequestState.queued.name,
      'byUid': by.uid,
      'at': const ServerTime(),
    }),
    ...AuditWrites.of(by, AuditAction.requestSwitches, _switches),
  ]);

  @override
  Future<Result<void>> withdraw(Staff by) => _commit([
    DocUpdate(_request, {'state': RequestState.withdrawn.name}),
    ...AuditWrites.of(by, AuditAction.withdrawSwitches, _switches),
  ]);

  @override
  Future<Result<void>> setOnlineOff(Staff by, {required bool isOff}) =>
      _commit([
        DocUpdate(_flags, {FlagKeys.emergencyOnlineOff: isOff}),
        ...AuditWrites.of(
          by,
          isOff ? AuditAction.onlineOff : AuditAction.onlineOn,
          _online,
        ),
      ]);

  Future<Result<void>> _commit(List<DocWrite> writes) async {
    try {
      await _store.commit(writes);
      return const Ok(null);
    } on Object catch (e) {
      return Err(firebaseFailure(e));
    }
  }
}
