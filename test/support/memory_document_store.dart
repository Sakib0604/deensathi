import 'dart:async';

import 'package:deensathi/core/auth/auth_repository.dart';
import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/document_store.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.currentUid, this.failure});

  @override
  String? currentUid;
  AppFailure? failure;
  int signIns = 0;

  @override
  String? googleEmail;

  @override
  bool supportsGoogle = true;

  /// The account the chosen Google user already has, if any.
  String? otherUid;

  @override
  Future<Result<void>> signInWithGoogle({
    required Future<Result<void>> Function(String uid) leaveOld,
  }) async {
    if (failure case final failure?) return Err(failure);
    if ((currentUid, otherUid) case (final old?, final _?)) {
      final left = await leaveOld(old);
      if (left is Err) return left;
    }
    currentUid = otherUid ?? currentUid ?? 'me';
    googleEmail = 'rafi@example.com';
    return const Ok(null);
  }

  @override
  Future<Result<void>> signOut() async {
    if (failure case final failure?) return Err(failure);
    currentUid = null;
    googleEmail = null;
    return const Ok(null);
  }

  @override
  Future<Result<String>> signIn() async {
    signIns++;
    if (failure case final failure?) return Err(failure);
    return Ok(currentUid ??= 'me');
  }

  @override
  Future<Result<void>> deleteAccount() async {
    if (failure case final failure?) return Err(failure);
    currentUid = null;
    googleEmail = null;
    return const Ok(null);
  }
}

/// Documents in memory that really apply the writes, live. It has no
/// security rules (the emulator tests cover those), except that a group
/// refuses people who aren't in it.
class MemoryDocumentStore implements DocumentStore {
  MemoryDocumentStore(this.auth, {this.isStaff = false});

  final AuthRepository auth;

  /// Staff may also read groups they aren't in.
  final bool isStaff;
  final Map<String, Map<String, Object?>> docs = {};
  final StreamController<void> _changes = StreamController.broadcast();

  /// Thrown by the next commit, once.
  AppFailure? nextFailure;

  /// Thrown by the next read, once.
  AppFailure? nextReadFailure;

  /// Commits wait for this when set.
  Completer<void>? gate;
  int commits = 0;

  void changed() => _changes.add(null);

  Map<String, Object?>? _read(String path) {
    final doc = docs[path];
    if (path.startsWith('groups/') && !isStaff) {
      final members = doc?['members'] as Map<String, Object?>?;
      if (members == null || !members.containsKey(auth.currentUid)) {
        throw const AppFailure(FailureType.forbidden);
      }
    }
    return doc == null ? null : _copy(doc);
  }

  @override
  Future<Map<String, Object?>?> get(String path) async {
    if (nextReadFailure case final failure?) {
      nextReadFailure = null;
      throw failure;
    }
    return _read(path);
  }

  @override
  Future<List<StoredDoc>> list(
    String collection, {
    (String, Object)? where,
    String? newestBy,
    int limit = 100,
  }) async {
    final found = <StoredDoc>[
      for (final MapEntry(key: path, value: doc) in docs.entries)
        if (path.startsWith('$collection/') &&
            !path.substring(collection.length + 1).contains('/') &&
            (where == null || doc[where.$1] == where.$2))
          (id: path.split('/').last, data: _copy(doc)),
    ];
    if (newestBy != null) {
      found.sort(
        (a, b) => (b.data[newestBy]! as DateTime).compareTo(
          a.data[newestBy]! as DateTime,
        ),
      );
    }
    return found.take(limit).toList();
  }

  @override
  Stream<Map<String, Object?>?> watch(String path) async* {
    yield _read(path);
    await for (final _ in _changes.stream) {
      yield _read(path);
    }
  }

  @override
  Future<void> commit(List<DocWrite> writes) async {
    commits++;
    await gate?.future;
    if (nextFailure case final failure?) {
      nextFailure = null;
      throw failure;
    }
    for (final w in writes) {
      switch (w) {
        case DocCreate(:final path, :final data):
          docs[path] = {};
          data.forEach((k, v) => _set(docs[path]!, [k], v));
        case DocUpdate(:final path, :final changes):
          final doc = docs[path];
          if (doc == null) throw const AppFailure(FailureType.notFound);
          changes.forEach((k, v) => _set(doc, k.split('.'), v));
        case DocMerge(:final path, :final changes):
          final doc = docs[path] ??= {};
          changes.forEach((k, v) => _set(doc, k.split('.'), v));
        case DocDelete(:final path):
          docs.remove(path);
      }
    }
    changed();
  }

  static void _set(Map<String, Object?> doc, List<String> path, Object? v) {
    var node = doc;
    for (final p in path.take(path.length - 1)) {
      node = (node[p] ??= <String, Object?>{}) as Map<String, Object?>;
    }
    final old = node[path.last];
    if (v is RemoveField) {
      node.remove(path.last);
      return;
    }
    node[path.last] = switch (v) {
      ServerTime() => DateTime.now(),
      Increment(:final by) => (old! as int) + by,
      AddToList(:final value) => [...?(old as List?), value],
      RemoveFromList(:final value) => [
        for (final x in (old as List?) ?? const <Object?>[])
          if (x != value) x,
      ],
      _ => _plain(v),
    };
  }

  static Object? _plain(Object? v) => switch (v) {
    ServerTime() => DateTime.now(),
    Map() => {for (final e in v.entries) '${e.key}': _plain(e.value)},
    List() => [...v],
    _ => v,
  };

  static Map<String, Object?> _copy(Map<String, Object?> doc) =>
      _plain(doc)! as Map<String, Object?>;
}

/// A group with [me] in it. Juz: number → (uid, status).
Map<String, Object?> groupDoc({
  required Map<String, String> members,
  required DateTime deadline,
  String name = 'আমাদের পরিবার',
  String? ownerUid,
  String splitMode = 'choose',
  String status = 'active',
  int maxMembers = 10,
  Map<int, (String, String)> juz = const {},
}) => {
  'name': name,
  'ownerUid': ownerUid ?? members.keys.first,
  'splitMode': splitMode,
  'deadline': deadline,
  'maxMembers': maxMembers,
  'status': status,
  'round': 1,
  'inviteCode': 'A' * 22,
  'members': <String, Object?>{
    for (final (i, e) in members.entries.indexed)
      e.key: {'name': e.value, 'joinedAt': DateTime(2026, 12, 1 + i)},
  },
  'juz': <String, Object?>{
    for (final e in juz.entries)
      '${e.key}': {'uid': e.value.$1, 'status': e.value.$2},
  },
  'doneCount': juz.values.where((c) => c.$2 == 'done').length,
};

Map<String, Object?> userDoc(
  String name, {
  List<String> groups = const [],
  List<String> owned = const [],
  bool blocked = false,
}) => {
  'displayName': name,
  'blocked': blocked,
  'groupIds': [...groups],
  'ownedGroupIds': [...owned],
};
