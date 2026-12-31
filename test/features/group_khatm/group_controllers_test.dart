import 'dart:async';

import 'package:deensathi/core/auth/auth_providers.dart';
import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/firestore_document_store.dart';
import 'package:deensathi/features/account/presentation/controllers/account_deletion_controller.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_input.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_account_controller.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_actions_controller.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_form_controller.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_join_controller.dart';
import 'package:deensathi/features/group_khatm/presentation/controllers/group_providers.dart';
import 'package:deensathi/features/tracker/data/tracker_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/memory_document_store.dart';

FailureType? _error(Result<Object?>? r) => switch (r) {
  Err(:final failure) => failure.type,
  _ => null,
};

void main() {
  final today = DateTime(2027, 2, 9);
  late FakeAuthRepository auth;
  late MemoryDocumentStore store;
  late ProviderContainer container;

  void start({String? uid}) {
    auth = FakeAuthRepository(currentUid: uid);
    store = MemoryDocumentStore(auth);
    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        documentStoreProvider.overrideWithValue(store),
        todayProvider.overrideWithValue(today),
        trackerRepositoryProvider.overrideWithValue(
          InMemoryTrackerRepository(),
        ),
      ],
    );
    addTearDown(container.dispose);
  }

  /// A signed-in owner looking at group `g`, with one other member.
  Future<GroupActionsController> inGroup({
    Map<int, (String, String)> juz = const {},
  }) async {
    start(uid: 'me');
    store.docs['users/me'] = userDoc('Me', groups: ['g'], owned: ['g']);
    store.docs['users/bela'] = userDoc('Bela', groups: ['g']);
    store.docs['groups/g'] = groupDoc(
      members: {'me': 'Me', 'bela': 'Bela'},
      deadline: DateTime(2027, 2, 20),
      juz: juz,
    );
    store.docs['inviteCodes/${'A' * 22}'] = {'groupId': 'g'};
    container
      ..listen(groupProvider('g'), (_, _) {})
      ..listen(groupActionsProvider('g'), (_, _) {});
    await container.read(groupAccountProvider.future);
    await container.read(groupProvider('g').future);
    return container.read(groupActionsProvider('g').notifier);
  }

  group('deleting the account', () {
    test('leaves the groups, erases the profile, signs out', () async {
      await inGroup(juz: {1: ('me', 'done')});
      final deletion = container.read(accountDeletionProvider.notifier);
      final first = deletion.run();
      expect(await deletion.run(), isNull, reason: 'already running');
      expect(await first, isA<Ok<void>>());
      expect(auth.currentUid, isNull);
      expect(store.docs.keys, isNot(contains('users/me')));
      final group = store.docs['groups/g']!;
      expect((group['members']! as Map).keys, ['bela']);
      expect([group['ownerUid'], group['doneCount']], ['bela', 1]);
      expect(await container.read(groupAccountProvider.future), isNull);
      expect(container.read(accountDeletionProvider), isFalse);
    });

    test('a failure keeps the sign-in, and trying again finishes', () async {
      await inGroup();
      final deletion = container.read(accountDeletionProvider.notifier);
      store.nextFailure = const AppFailure(FailureType.noInternet);
      expect(_error(await deletion.run()), FailureType.noInternet);
      expect(auth.currentUid, 'me');
      expect(store.docs.keys, contains('users/me'));

      auth.failure = const AppFailure(FailureType.noInternet);
      expect(_error(await deletion.run()), FailureType.noInternet);
      expect(store.docs.keys, isNot(contains('users/me')));
      expect(container.read(hasAccountProvider), isTrue);

      auth.failure = null;
      expect(await deletion.run(), isA<Ok<void>>());
      expect(container.read(hasAccountProvider), isFalse);
    });

    test('without an account there is nothing to do', () async {
      start();
      final deletion = container.read(accountDeletionProvider.notifier);
      expect(await deletion.run(), isA<Ok<void>>());
      expect(store.commits, 0);
    });
  });

  group('the account', () {
    test('looking around signs nobody in', () async {
      start();
      expect(await container.read(groupAccountProvider.future), isNull);
      expect([auth.signIns, store.commits], [0, 0]);
    });

    test('the first name signs in and creates the profile', () async {
      start();
      await container.read(groupAccountProvider.future);
      final account = container.read(groupAccountProvider.notifier);
      expect(await account.saveName('রাফি'), isA<Ok<void>>());
      expect(auth.signIns, 1);
      expect(store.docs['users/me']!['displayName'], 'রাফি');
      expect(container.read(groupAccountProvider).value!.displayName, 'রাফি');
    });

    test('a failed sign-in saves nothing', () async {
      start();
      auth.failure = const AppFailure(FailureType.noInternet);
      final account = container.read(groupAccountProvider.notifier);
      expect(_error(await account.saveName('x')), FailureType.noInternet);
      expect(store.commits, 0);
      expect(container.read(groupAccountProvider).value, isNull);
    });

    test('a new name reaches the groups too', () async {
      await inGroup();
      final account = container.read(groupAccountProvider.notifier);
      await account.saveName('New');
      await pumpEventQueue();
      final group = container.read(groupProvider('g')).value!;
      expect(group.members['me']!.name, 'New');
      expect(container.read(groupAccountProvider).value!.groupIds, ['g']);
    });
  });

  group('the form', () {
    test('creates a group within Ramadan by default', () async {
      start(uid: 'me');
      store.docs['users/me'] = userDoc('Me');
      await container.read(groupAccountProvider.future);
      container.listen(groupFormProvider(null), (_, _) {});
      final form = container.read(groupFormProvider(null).notifier);
      expect(
        container.read(groupFormProvider(null)).deadline,
        GroupDeadline.withinRamadan,
      );
      form
        ..setSplitMode(SplitMode.even)
        ..setMaxMembers(5);
      final id = (await form.save('Family'))!.getOrThrow();
      final doc = store.docs['groups/$id']!;
      expect(
        [doc['name'], doc['splitMode'], doc['maxMembers']],
        ['Family', 'even', 5],
      );
      // 1448: 9 Feb to 10 Mar, so it ends as 11 March begins.
      expect(doc['deadline'], DateTime(2027, 3, 11));
      final profile = container.read(groupAccountProvider).value!;
      expect(
        [profile.groupIds, profile.ownedGroupIds],
        [
          [id],
          [id],
        ],
      );
    });

    test('long before Ramadan, 20 days is the default', () {
      start();
      final early = ProviderContainer(
        overrides: [todayProvider.overrideWithValue(DateTime(2026, 8))],
      );
      addTearDown(early.dispose);
      expect(
        early.read(groupFormProvider(null)).deadline,
        GroupDeadline.twentyDays,
      );
      expect(
        early.read(groupDeadlinesProvider).keys,
        isNot(contains(GroupDeadline.withinRamadan)),
      );
    });

    test('settings start from the group and keep its date', () async {
      await inGroup();
      container.listen(groupFormProvider('g'), (_, _) {});
      final form = container.read(groupFormProvider('g').notifier);
      expect(container.read(groupFormProvider('g')).deadline, isNull);
      form.setMaxMembers(20);
      await form.save('Renamed');
      final doc = store.docs['groups/g']!;
      expect(
        [doc['name'], doc['maxMembers'], doc['deadline']],
        ['Renamed', 20, DateTime(2027, 2, 20)],
      );
    });
  });

  test('joining adds the group to the list; a wrong code does not', () async {
    start(uid: 'me');
    store.docs['users/me'] = userDoc('Me');
    store.docs['groups/g'] = groupDoc(
      members: {'bela': 'Bela'},
      deadline: DateTime(2027, 2, 20),
    );
    store.docs['inviteCodes/${'A' * 22}'] = {'groupId': 'g'};
    await container.read(groupAccountProvider.future);
    container.listen(groupJoinProvider, (_, _) {});
    final join = container.read(groupJoinProvider.notifier);
    expect(_error(await join.join('B' * 22)), FailureType.notFound);
    expect(container.read(groupAccountProvider).value!.groupIds, isEmpty);
    expect((await join.join('A' * 22))!.getOrThrow(), 'g');
    expect(container.read(groupAccountProvider).value!.groupIds, ['g']);
  });

  group('inside a group', () {
    test('a change shows up live, and one runs at a time', () async {
      final actions = await inGroup();
      store.gate = Completer();
      final first = actions.claim(7);
      expect(container.read(groupActionsProvider('g')), isTrue);
      expect(await actions.claim(8), isNull, reason: 'ignored while busy');
      store.gate!.complete();
      expect(await first, isA<Ok<void>>());
      await pumpEventQueue();
      expect(container.read(groupActionsProvider('g')), isFalse);
      expect(container.read(groupProvider('g')).value!.juzOf('me'), [7]);
    });

    test('a failure is returned and the next try works', () async {
      final actions = await inGroup();
      store.nextFailure = const AppFailure(FailureType.noInternet);
      expect(_error(await actions.claim(7)), FailureType.noInternet);
      expect(await actions.claim(7), isA<Ok<void>>());
    });

    test('handing over keeps the group, leaving drops it', () async {
      final actions = await inGroup();
      await actions.handOver('bela');
      await pumpEventQueue();
      var me = container.read(groupAccountProvider).value!;
      expect(
        [me.groupIds, me.ownedGroupIds],
        [
          ['g'],
          isEmpty,
        ],
      );
      expect(await actions.leave(), isA<Ok<void>>());
      me = container.read(groupAccountProvider).value!;
      expect(me.groupIds, isEmpty);
      expect(
        container.read(groupActionsProvider('g')),
        isTrue,
        reason: 'stays busy until the screen closes',
      );
    });

    test('another round starts empty', () async {
      final actions = await inGroup(
        juz: {for (var n = 1; n <= 30; n++) n: ('me', 'done')},
      );
      store.docs['groups/g']!['status'] = 'completed';
      store.changed();
      await pumpEventQueue();
      await actions.startRound(DateTime(2027, 3, 11));
      await pumpEventQueue();
      final group = container.read(groupProvider('g')).value!;
      expect([group.round, group.doneCount], [2, 0]);
      expect(group.status, GroupStatus.active);
    });
  });
}
