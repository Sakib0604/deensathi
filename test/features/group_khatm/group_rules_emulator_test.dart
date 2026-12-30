import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/document_store.dart';
import 'package:deensathi/features/group_khatm/data/repositories/firestore_group_khatm_repository.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_profile.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_document_store.dart';

/// The app's own writes against the real security rules. Run with
/// `firebase/test/run.sh`; skipped in a plain `flutter test`.
FirestoreGroupKhatmRepository _as(String uid) =>
    FirestoreGroupKhatmRepository(EmulatorDocumentStore(uid));

Future<GroupProfile> _me(String uid) async =>
    (await _as(uid).profile(uid)).getOrThrow()!;

Future<GroupKhatm> _see(String id, String uid) async =>
    (await _as(uid).watchGroup(id).first).getOrThrow();

FailureType? _error(Result<Object?> r) =>
    r.fold(onOk: (_) => null, onErr: (f) => f.type);

void _ok(Result<Object?> r) =>
    r.fold(onOk: (_) {}, onErr: (f) => fail('refused: $f'));

GroupSettings _settings({int max = 5, String name = 'আমাদের পরিবার'}) =>
    GroupSettings(
      name: name,
      splitMode: SplitMode.choose,
      deadline: DateTime.now().add(const Duration(days: 20)),
      maxMembers: max,
    );

/// A group owned by `owner`, with `bela` and `chad` as members.
Future<String> _group({int max = 5}) async {
  for (final uid in ['owner', 'bela', 'chad', 'dina']) {
    _ok(await _as(uid).saveDisplayName(uid, 'Name $uid'));
  }
  final id = (await _as(
    'owner',
  ).create(await _me('owner'), _settings(max: max))).getOrThrow();
  final code = (await _see(id, 'owner')).inviteCode;
  for (final uid in ['bela', 'chad']) {
    expect((await _as(uid).join(await _me(uid), code)).getOrThrow(), id);
  }
  return id;
}

void main() {
  final skip = EmulatorDocumentStore.host == null
      ? 'needs the Firestore emulator (firebase/test/run.sh)'
      : null;

  group('app writes against firestore.rules', skip: skip, () {
    setUp(() async {
      await EmulatorDocumentStore.clear();
      await const EmulatorDocumentStore(null).commit([
        const DocCreate('config/flags', {
          'feature_group_khatm': true,
          'emergency_online_off': false,
        }),
      ]);
    });

    test('name, create, join, and see each other', () async {
      final id = await _group();
      final g = await _see(id, 'bela');
      expect(g.name, 'আমাদের পরিবার');
      expect(
        [for (final m in g.membersByJoining) m.uid],
        ['owner', 'bela', 'chad'],
      );
      expect((await _me('owner')).ownedGroupIds, [id]);
      expect((await _me('bela')).groupIds, [id]);
      expect(
        (await _as(
          'dina',
        ).profile('nobody')).fold(onOk: (_) => null, onErr: (f) => f.type),
        FailureType.forbidden,
      );
    });

    test('joining: wrong code, full group, already in', () async {
      final id = await _group(max: 3);
      final code = (await _see(id, 'owner')).inviteCode;
      final dina = await _me('dina');
      expect(
        _error(await _as('dina').join(dina, 'x' * 22)),
        FailureType.notFound,
      );
      expect(_error(await _as('dina').join(dina, 'x')), FailureType.notFound);
      expect(_error(await _as('dina').join(dina, code)), FailureType.forbidden);
      _ok(await _as('bela').join(await _me('bela'), code));
    });

    test('claim, finish, undo, release', () async {
      final id = await _group();
      final bela = _as('bela');
      _ok(await bela.claim(await _see(id, 'bela'), 7, 'bela'));
      _ok(await bela.markDone(await _see(id, 'bela'), 7, 'bela'));
      expect((await _see(id, 'owner')).doneCount, 1);
      _ok(await bela.undoDone(await _see(id, 'bela'), 7, 'bela'));
      _ok(await bela.release(await _see(id, 'bela'), 7, 'bela'));
      expect((await _see(id, 'owner')).juz, isEmpty);
    });

    test('an old view: too late is a conflict, still possible works', () async {
      final id = await _group();
      final old = await _see(id, 'chad');
      _ok(await _as('bela').claim(old, 7, 'bela'));
      expect(
        _error(await _as('chad').claim(old, 7, 'chad')),
        FailureType.conflict,
      );
      _ok(await _as('chad').claim(old, 8, 'chad'));
      // Chad's view doesn't show juz 8 as theirs yet.
      _ok(await _as('chad').markDone(old, 8, 'chad'));
    });

    test('split evenly, finish everything, another round', () async {
      final id = await _group();
      _ok(await _as('bela').claim(await _see(id, 'bela'), 30, 'bela'));
      _ok(await _as('bela').markDone(await _see(id, 'bela'), 30, 'bela'));
      _ok(await _as('owner').splitEvenly(await _see(id, 'owner')));
      var g = await _see(id, 'owner');
      expect(g.freeJuz, isEmpty);
      expect(g.juz[30]!.isDone, isTrue);
      expect(
        [
          for (final u in ['owner', 'bela', 'chad']) g.juzOf(u).length,
        ],
        [10, 10, 10],
      );

      // The last two finish at the same time, from the same view.
      final left = [for (var n = 1; n < 30; n++) n];
      for (final n in left.take(27)) {
        final uid = g.juz[n]!.uid;
        _ok(await _as(uid).markDone(await _see(id, uid), n, uid));
      }
      g = await _see(id, 'owner');
      for (final n in left.skip(27)) {
        final uid = g.juz[n]!.uid;
        _ok(await _as(uid).markDone(g, n, uid));
      }
      g = await _see(id, 'owner');
      expect(g.status, GroupStatus.completed);

      final deadline = DateTime.now().add(const Duration(days: 10));
      _ok(await _as('owner').startRound(g, deadline));
      g = await _see(id, 'owner');
      expect([g.round, g.doneCount, g.members.length], [2, 0, 3]);
      expect(g.status, GroupStatus.active);
    });

    test('splitting from an old view keeps what was read since', () async {
      final id = await _group();
      _ok(await _as('bela').claim(await _see(id, 'bela'), 15, 'bela'));
      final old = await _see(id, 'owner');
      _ok(await _as('bela').markDone(await _see(id, 'bela'), 15, 'bela'));
      _ok(await _as('owner').splitEvenly(old));
      final g = await _see(id, 'owner');
      expect(g.juz[15]!.isDone, isTrue);
      expect(g.juz.length, 30);
    });

    test('the owner assigns, changes settings and hands over', () async {
      final id = await _group();
      final owner = _as('owner');
      _ok(await owner.assign(await _see(id, 'owner'), 3, 'chad'));
      _ok(
        await owner.changeSettings(
          await _see(id, 'owner'),
          _settings(name: 'New', max: 9),
        ),
      );
      _ok(await owner.handOver(await _see(id, 'owner'), 'bela'));
      final g = await _see(id, 'bela');
      expect([g.name, g.maxMembers, g.ownerUid], ['New', 9, 'bela']);
      expect(g.juzOf('chad'), [3]);
      expect((await _me('owner')).ownedGroupIds, isEmpty);
    });

    test('a removed member cannot return with the old code', () async {
      final id = await _group();
      final code = (await _see(id, 'owner')).inviteCode;
      _ok(await _as('owner').removeMember(await _see(id, 'owner'), 'bela'));
      expect(
        _error(await _as('bela').watchGroup(id).first),
        FailureType.forbidden,
      );
      _ok(await _as('bela').forget(id, 'bela'));
      expect(
        _error(await _as('bela').join(await _me('bela'), code)),
        FailureType.notFound,
      );
      final newCode = (await _see(id, 'owner')).inviteCode;
      _ok(await _as('dina').join(await _me('dina'), newCode));
      _ok(await _as('owner').replaceInvite(await _see(id, 'owner')));
    });

    test('everyone leaves: succession, then the group is deleted', () async {
      final id = await _group();
      final code = (await _see(id, 'owner')).inviteCode;
      _ok(await _as('owner').leave(await _see(id, 'owner'), 'owner'));
      expect((await _see(id, 'bela')).ownerUid, 'bela');
      _ok(await _as('chad').leave(await _see(id, 'chad'), 'chad'));
      _ok(await _as('bela').leave(await _see(id, 'bela'), 'bela'));
      const admin = EmulatorDocumentStore(null);
      expect(await admin.get('groups/$id'), isNull);
      expect(await admin.get('inviteCodes/$code'), isNull);
      for (final uid in ['owner', 'bela', 'chad']) {
        expect((await _me(uid)).groupIds, isEmpty, reason: uid);
      }
    });

    test('deleting a group, and renaming in every group', () async {
      final id = await _group();
      _ok(await _as('bela').saveDisplayName('bela', 'বেলা'));
      expect((await _see(id, 'chad')).members['bela']!.name, 'বেলা');
      expect(
        _error(await _as('bela').delete(await _see(id, 'bela'))),
        FailureType.forbidden,
      );
      _ok(await _as('owner').delete(await _see(id, 'owner')));
      // A group that is gone doesn't stop a rename.
      _ok(await _as('bela').saveDisplayName('bela', 'Bela'));
      _ok(await _as('bela').forget(id, 'bela'));
      expect((await _me('bela')).groupIds, isEmpty);
    });

    test('deleting the account: every group, then the profile', () async {
      final id = await _group();
      final alone = (await _as(
        'owner',
      ).create(await _me('owner'), _settings())).getOrThrow();
      _ok(await _as('owner').claim(await _see(id, 'owner'), 7, 'owner'));
      _ok(await _as('owner').markDone(await _see(id, 'owner'), 7, 'owner'));

      _ok(await _as('owner').deleteProfile('owner'));
      expect((await _as('owner').profile('owner')).getOrThrow(), isNull);
      final g = await _see(id, 'bela');
      expect(g.ownerUid, 'bela');
      expect(g.members.keys, isNot(contains('owner')));
      expect(g.doneCount, 1);
      const admin = EmulatorDocumentStore(null);
      expect(await admin.get('groups/$alone'), isNull);
      // Nothing left to do, and starting again is possible.
      _ok(await _as('owner').deleteProfile('owner'));
      _ok(await _as('owner').saveDisplayName('owner', 'Again'));
    });

    test('deleting: removed from a group, switched off, blocked', () async {
      final id = await _group();
      _ok(await _as('owner').removeMember(await _see(id, 'owner'), 'bela'));
      const admin = EmulatorDocumentStore(null);
      await admin.commit([
        const DocUpdate('config/flags', {'feature_group_khatm': false}),
        const DocUpdate('users/chad', {'blocked': true}),
      ]);
      _ok(await _as('bela').deleteProfile('bela'));
      expect(await admin.get('users/bela'), isNull);

      expect(
        _error(await _as('chad').deleteProfile('chad')),
        FailureType.forbidden,
      );
      expect((await _me('chad')).groupIds, isEmpty);
      expect((await _see(id, 'owner')).members.keys, ['owner']);
    });

    test('reports: a member, the group, once each', () async {
      final g = await _see(await _group(), 'bela');
      Future<Result<void>> report([String? uid]) => _as('bela').report(
        g,
        reporterUid: 'bela',
        reason: ReportReason.name,
        memberUid: uid,
      );
      _ok(await report('chad'));
      _ok(await report());
      expect(_error(await report('chad')), FailureType.forbidden);
      // Not in the group.
      expect(_error(await report('dina')), FailureType.forbidden);
    });

    test('every report reason is accepted', () async {
      final g = await _see(await _group(), 'bela');
      const pairs = [
        ('bela', 'chad'),
        ('bela', 'owner'),
        ('chad', 'bela'),
        ('owner', 'bela'),
      ];
      for (final (i, reason) in ReportReason.values.indexed) {
        final (from, about) = pairs[i];
        _ok(
          await _as(
            from,
          ).report(g, reporterUid: from, reason: reason, memberUid: about),
        );
      }
    });
  });
}
