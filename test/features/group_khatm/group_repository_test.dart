import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/document_store.dart';
import 'package:deensathi/core/firestore/firebase_failure.dart';
import 'package:deensathi/features/group_khatm/data/dto/group_dto.dart';
import 'package:deensathi/features/group_khatm/data/repositories/firestore_group_khatm_repository.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_limits.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_profile.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_settings.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers from [docs] and fails commits with the queued [failures].
class _FakeStore implements DocumentStore {
  Map<String, Map<String, Object?>> docs = {};
  final List<FailureType?> failures = [];
  final List<List<DocWrite>> commits = [];
  int reads = 0;

  @override
  Future<Map<String, Object?>?> get(String path) async {
    reads++;
    return docs[path];
  }

  @override
  Future<List<StoredDoc>> list(
    String collection, {
    (String, Object)? where,
    String? newestBy,
    int limit = 100,
  }) => throw UnimplementedError();

  @override
  Stream<Map<String, Object?>?> watch(String path) => Stream.value(docs[path]);

  @override
  Future<void> commit(List<DocWrite> writes) async {
    commits.add(writes);
    final type = failures.isEmpty ? null : failures.removeAt(0);
    if (type != null) throw AppFailure(type);
  }
}

final _at = DateTime(2027);

Map<String, Object?> _doc({Map<String, Object?> juz = const {}}) => {
  'name': 'Family',
  'ownerUid': 'owner',
  'splitMode': 'even',
  'deadline': _at,
  'maxMembers': 5,
  'status': 'active',
  'round': 1,
  'inviteCode': 'c' * 22,
  'members': {
    for (final uid in ['owner', 'bela']) uid: {'name': uid, 'joinedAt': _at},
  },
  'juz': juz,
};

FailureType? _error(Result<Object?> r) =>
    r.fold(onOk: (_) => null, onErr: (f) => f.type);

void main() {
  late _FakeStore store;
  late FirestoreGroupKhatmRepository repo;
  final family = GroupDto.group('g', _doc())!;

  setUp(() {
    store = _FakeStore()..docs['groups/g'] = _doc();
    repo = FirestoreGroupKhatmRepository(store);
  });

  group('a change', () {
    test('costs one write and no read when it is accepted', () async {
      expect(_error(await repo.claim(family, 7, 'bela')), isNull);
      expect([store.commits.length, store.reads], [1, 0]);
    });

    test('is tried once more with the newest group, then given up', () async {
      store.failures.add(FailureType.forbidden);
      expect(_error(await repo.claim(family, 7, 'bela')), isNull);
      expect([store.commits.length, store.reads], [2, 1]);

      store.failures.addAll([FailureType.forbidden, FailureType.forbidden]);
      expect(
        _error(await repo.claim(family, 7, 'bela')),
        FailureType.forbidden,
      );
    });

    test('is a conflict when the newest group no longer allows it', () async {
      store
        ..failures.add(FailureType.forbidden)
        ..docs['groups/g'] = _doc(
          juz: {
            '7': {'uid': 'owner', 'status': 'claimed'},
          },
        );
      expect(_error(await repo.claim(family, 7, 'bela')), FailureType.conflict);
      expect(store.commits.length, 1);
    });

    test('is not repeated when offline or out of quota', () async {
      for (final type in [FailureType.noInternet, FailureType.serverBusy]) {
        store
          ..commits.clear()
          ..failures.add(type);
        expect(_error(await repo.claim(family, 7, 'bela')), type);
        expect(store.commits.length, 1);
      }
    });
  });

  test('limits and blocks are known without asking the server', () async {
    final settings = GroupSettings(
      name: 'x',
      splitMode: SplitMode.choose,
      deadline: _at,
      maxMembers: 5,
    );
    final ids = [for (var i = 0; i < GroupLimits.maxGroupsPerUser; i++) '$i'];
    final full = GroupProfile(uid: 'u', displayName: 'U', groupIds: ids);
    final owns = GroupProfile(
      uid: 'u',
      displayName: 'U',
      groupIds: ids.sublist(0, 5),
      ownedGroupIds: ids.sublist(0, 5),
    );
    const blocked = GroupProfile(uid: 'u', displayName: 'U', isBlocked: true);
    for (final p in [full, owns]) {
      expect(_error(await repo.create(p, settings)), FailureType.limitReached);
    }
    expect(_error(await repo.create(blocked, settings)), FailureType.forbidden);
    expect(store.commits, isEmpty);
  });

  test('a missing or unreadable group is "not found"', () async {
    expect(_error(await repo.watchGroup('other').first), FailureType.notFound);
    store.docs['groups/g'] = {'name': 'half'};
    expect(_error(await repo.watchGroup('g').first), FailureType.notFound);
  });

  test('bad entries inside a group are skipped', () {
    final g = GroupDto.group('g', {
      ..._doc(
        juz: {
          '1': {'uid': 'bela', 'status': 'done'},
          '2': {'uid': 'bela', 'status': 'eaten'},
          '3': 'x',
          '31': {'uid': 'bela', 'status': 'done'},
          'x': {'uid': 'bela', 'status': 'done'},
        },
      ),
      'members': {
        'bela': {'name': 'Bela', 'joinedAt': _at},
        'odd': {'name': 5},
      },
      'status': 'new-status',
    })!;
    expect(g.juz.keys, [1]);
    expect(g.members.keys, ['bela']);
    expect(g.status, GroupStatus.archived, reason: 'unknown = read-only');
  });

  test('Firebase errors become app failures', () {
    FailureType type(String code) => firebaseFailure(
      FirebaseException(plugin: 'cloud_firestore', code: code),
    ).type;
    expect(type('permission-denied'), FailureType.forbidden);
    expect(type('unavailable'), FailureType.noInternet);
    expect(type('resource-exhausted'), FailureType.serverBusy);
    expect(type('aborted'), FailureType.conflict);
    expect(type('surprise'), FailureType.unknown);
  });
}
