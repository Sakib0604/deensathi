import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/firestore/document_store.dart';
import 'package:deensathi/core/firestore/firebase_failure.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FirestoreDocumentStore implements DocumentStore {
  const FirestoreDocumentStore();

  static const Duration _timeout = Duration(seconds: 15);

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  @override
  Future<Map<String, Object?>?> get(String path) async {
    final ref = _db.doc(path);
    try {
      return _decode((await ref.get().timeout(_timeout)).data());
    } on Object catch (e) {
      final failure = firebaseFailure(e);
      // Refused is an answer; anything else may still have a saved copy.
      if (failure.type.isRefusal) throw failure;
      try {
        final saved = await ref.get(const GetOptions(source: Source.cache));
        if (saved.exists) return _decode(saved.data());
      } on Object {
        // No copy on this phone: report the first problem.
      }
      throw failure;
    }
  }

  @override
  Stream<Map<String, Object?>?> watch(String path) => _db
      .doc(path)
      .snapshots()
      .map((s) {
        // Offline with no saved copy looks like a missing document.
        if (!s.exists && s.metadata.isFromCache) {
          throw const AppFailure(FailureType.noInternet);
        }
        return _decode(s.data());
      })
      .handleError((Object e) => throw firebaseFailure(e));

  @override
  Future<List<StoredDoc>> list(
    String collection, {
    (String, Object)? where,
    String? newestBy,
    int limit = 100,
  }) async {
    Query<Map<String, dynamic>> query = _db.collection(collection);
    if (where case (final field, final value)) {
      query = query.where(field, isEqualTo: value);
    }
    if (newestBy != null) query = query.orderBy(newestBy, descending: true);
    try {
      final result = await query
          .limit(limit)
          .get(const GetOptions(source: Source.server))
          .timeout(_timeout);
      return [
        for (final d in result.docs) (id: d.id, data: _decode(d.data())!),
      ];
    } on Object catch (e) {
      throw firebaseFailure(e);
    }
  }

  /// A transaction without reads: like a batch, but it needs the server.
  @override
  Future<void> commit(List<DocWrite> writes) async {
    try {
      await _db.runTransaction((t) async {
        for (final w in writes) {
          final ref = _db.doc(w.path);
          switch (w) {
            case DocCreate(:final data):
              t.set(ref, _encodeMap(data));
            case DocUpdate(:final changes):
              t.update(ref, _encodeMap(changes));
            case DocMerge(:final changes):
              t.set(ref, _encodeMap(_nested(changes)), SetOptions(merge: true));
            case DocDelete():
              t.delete(ref);
          }
        }
      }, timeout: _timeout);
    } on Object catch (e) {
      throw firebaseFailure(e);
    }
  }

  /// `{'a.b': 1}` as `{'a': {'b': 1}}`: only updates understand dots.
  static Map<String, Object?> _nested(Map<String, Object?> changes) {
    final result = <String, Object?>{};
    for (final MapEntry(:key, :value) in changes.entries) {
      final path = key.split('.');
      var node = result;
      for (final p in path.take(path.length - 1)) {
        node = (node[p] ??= <String, Object?>{}) as Map<String, Object?>;
      }
      node[path.last] = value;
    }
    return result;
  }

  static Map<String, Object?> _encodeMap(Map<Object?, Object?> map) => {
    for (final e in map.entries) '${e.key}': _encode(e.value),
  };

  static Object? _encode(Object? value) => switch (value) {
    ServerTime() => FieldValue.serverTimestamp(),
    RemoveField() => FieldValue.delete(),
    Increment(:final by) => FieldValue.increment(by),
    AddToList(:final value) => FieldValue.arrayUnion([value]),
    RemoveFromList(:final value) => FieldValue.arrayRemove([value]),
    final DateTime time => Timestamp.fromDate(time),
    final Map<Object?, Object?> map => _encodeMap(map),
    _ => value,
  };

  static Map<String, Object?>? _decode(Map<String, dynamic>? data) =>
      data?.map((k, v) => MapEntry(k, _decodeValue(v)));

  static Object? _decodeValue(Object? value) => switch (value) {
    final Timestamp time => time.toDate(),
    final Map<Object?, Object?> map => {
      for (final e in map.entries) '${e.key}': _decodeValue(e.value),
    },
    final List<Object?> list => list.map(_decodeValue).toList(),
    _ => value,
  };
}

final documentStoreProvider = Provider<DocumentStore>(
  (ref) => const FirestoreDocumentStore(),
);
