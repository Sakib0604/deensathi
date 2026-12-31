import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/document_store.dart';
import 'package:deensathi/core/firestore/firebase_failure.dart';
import 'package:deensathi/features/admin/data/audit_writes.dart';
import 'package:deensathi/features/admin/domain/entities/audit_entry.dart';
import 'package:deensathi/features/admin/domain/entities/push_request.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/repositories/push_repository.dart';

/// The same document as `jobs/` (SendPush.java).
class FirestorePushRepository implements PushRepository {
  const FirestorePushRepository(this._store);

  final DocumentStore _store;

  static const String _path = 'admin/pushQueue';
  static const String _target = 'push';

  @override
  Future<Result<PushRequest?>> latest() async {
    try {
      return Ok(_read(await _store.get(_path)));
    } on Object catch (e) {
      return Err(firebaseFailure(e));
    }
  }

  static PushRequest? _read(Map<String, Object?>? d) {
    if (d case {
      'texts': final Map<Object?, Object?> texts,
      'state': final String state,
      'at': final DateTime at,
    }) {
      final known = PushState.values.asNameMap()[state];
      if (known == null) return null;
      return PushRequest(
        message: PushMessageDraft(
          texts: {
            for (final l in PushLanguage.values)
              if (texts[l.name] case {
                'title': final String title,
                'body': final String body,
              })
                l: PushText(title: title, body: body),
          },
          screen: PushScreen.fromRoute(d['route']),
        ),
        state: known,
        at: at,
        problem: d['problem'] is String ? d['problem']! as String : null,
      );
    }
    return null;
  }

  @override
  Future<Result<void>> queue(Staff by, PushMessageDraft message) => _commit([
    DocCreate(_path, {
      'texts': {
        for (final MapEntry(key: l, value: t) in message.texts.entries)
          l.name: {'title': t.title.trim(), 'body': t.body.trim()},
      },
      'route': message.screen?.route ?? '',
      'state': PushState.queued.name,
      'byUid': by.uid,
      'at': const ServerTime(),
    }),
    ...AuditWrites.of(by, AuditAction.queueMessage, _target),
  ]);

  @override
  Future<Result<void>> withdraw(Staff by) => _commit([
    DocUpdate(_path, {'state': PushState.withdrawn.name}),
    ...AuditWrites.of(by, AuditAction.withdrawMessage, _target),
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
