import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/document_store.dart';
import 'package:deensathi/core/firestore/firebase_failure.dart';
import 'package:deensathi/features/tracker/data/tracker_doc.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_log.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_sync.dart';
import 'package:deensathi/features/tracker/domain/repositories/tracker_sync_repository.dart';

class FirestoreTrackerSyncRepository implements TrackerSyncRepository {
  const FirestoreTrackerSyncRepository(this._store);

  final DocumentStore _store;

  @override
  Future<Result<OnlineTracker?>> read(String uid) => _run(() async {
    // The list first: it needs the server, so what follows isn't an old copy
    // from this phone.
    final months = await _store.list(TrackerDoc.months(uid));
    final user = await _store.get(TrackerDoc.user(uid));
    if (user == null || user['syncEnabled'] != true) return null;
    if (user['blocked'] == true) throw const AppFailure(FailureType.forbidden);
    final started = user['syncStartedAt'];
    return OnlineTracker(
      session: started is DateTime
          ? '$uid ${started.microsecondsSinceEpoch}'
          : uid,
      ticks: {for (final m in months) ...TrackerDoc.ticks(m)},
    );
  });

  @override
  Future<Result<void>> turnOn(String uid) => _run(() async {
    final user = await _store.get(TrackerDoc.user(uid));
    if (user != null && user['syncEnabled'] == true) return;
    const on = {
      'provider': 'google',
      'syncEnabled': true,
      'syncStartedAt': ServerTime(),
    };
    await _store.commit([
      if (user == null)
        // No name: that is asked for only when joining a group.
        DocCreate(TrackerDoc.user(uid), const {
          ...on,
          'blocked': false,
          'groupIds': <String>[],
          'ownedGroupIds': <String>[],
        })
      else
        DocUpdate(TrackerDoc.user(uid), on),
    ]);
  });

  @override
  Future<Result<void>> turnOff(String uid) => _run(() async {
    final months = await _store.list(TrackerDoc.months(uid));
    final user = await _store.get(TrackerDoc.user(uid));
    final writes = <DocWrite>[
      if (user?['syncEnabled'] == true)
        DocUpdate(TrackerDoc.user(uid), const {
          'syncEnabled': false,
          'syncStartedAt': RemoveField(),
        }),
      for (final m in months) DocDelete('${TrackerDoc.months(uid)}/${m.id}'),
    ];
    if (writes.isNotEmpty) await _store.commit(writes);
  });

  @override
  Future<Result<void>> send(String uid, Map<Tick, bool> changes) =>
      _run(() => _store.commit(TrackerDoc.changes(uid, changes)));

  static Future<Result<T>> _run<T>(Future<T> Function() action) async {
    try {
      return Ok(await action());
    } on Object catch (e) {
      return Err(firebaseFailure(e));
    }
  }
}
