import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/document_store.dart';
import 'package:deensathi/core/firestore/firebase_failure.dart';
import 'package:deensathi/features/admin/data/audit_writes.dart';
import 'package:deensathi/features/admin/domain/entities/audit_entry.dart';
import 'package:deensathi/features/admin/domain/entities/prayer_draft.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/repositories/prayer_draft_repository.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_input.dart';

/// The same documents as `jobs/` (PublishPrayerTimes.java).
class FirestorePrayerDraftRepository implements PrayerDraftRepository {
  const FirestorePrayerDraftRepository(this._store);

  final DocumentStore _store;

  static const String _draft = 'admin/prayerTimes';
  static const String _live = 'admin/prayerTimesLive';

  @override
  Future<Result<PrayerBoard>> board() async {
    try {
      final [draft, live] = await Future.wait([
        _store.get(_draft),
        _store.get(_live),
      ]);
      return Ok(
        PrayerBoard(
          live: _values(live?['values']),
          previous: _values(live?['previous']),
          publishedAt: switch (live?['at']) {
            final DateTime at => at,
            _ => null,
          },
          draft: _readDraft(draft),
        ),
      );
    } on Object catch (e) {
      return Err(firebaseFailure(e));
    }
  }

  static PrayerValues? _values(Object? json) =>
      json is Map ? PrayerValues.fromJson(json) : null;

  static PrayerDraft? _readDraft(Map<String, Object?>? d) {
    if (d case {
      'draftId': final String id,
      'state': final String state,
      'byUid': final String byUid,
      'at': final DateTime at,
    }) {
      final known = DraftState.values.asNameMap()[state];
      if (known == null) return null;
      return PrayerDraft(
        id: id,
        values: PrayerValues.fromJson(d['values']),
        state: known,
        byUid: byUid,
        at: at,
        refusal: d['refusal'] is String ? d['refusal']! as String : null,
      );
    }
    return null;
  }

  @override
  Future<Result<void>> submit(Staff by, PrayerValues values) {
    final id = GroupInput.newInviteCode(); // 128 random bits
    return _commit([
      DocCreate(_draft, {
        'values': values.toJson(),
        'draftId': id,
        'state': DraftState.draft.name,
        'byUid': by.uid,
        'at': const ServerTime(),
      }),
      ...AuditWrites.of(by, AuditAction.draftPrayerTimes, id),
    ]);
  }

  @override
  Future<Result<void>> withdraw(Staff by, PrayerDraft draft) => _commit([
    DocUpdate(_draft, {'state': DraftState.withdrawn.name}),
    ...AuditWrites.of(by, AuditAction.withdrawPrayerTimes, draft.id),
  ]);

  @override
  Future<Result<void>> decide(
    Staff by,
    PrayerDraft draft, {
    required bool approved,
  }) => _commit([
    DocUpdate(_draft, {
      'state': (approved ? DraftState.approved : DraftState.rejected).name,
      'reviewedBy': by.uid,
      'reviewedAt': const ServerTime(),
    }),
    ...AuditWrites.of(
      by,
      approved ? AuditAction.approvePrayerTimes : AuditAction.rejectPrayerTimes,
      draft.id,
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
