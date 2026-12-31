import 'dart:async';

import 'package:deensathi/core/auth/auth_providers.dart';
import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/firestore_document_store.dart';
import 'package:deensathi/features/tracker/data/repositories/prefs_tracker_repository.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_log.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_sync.dart';
import 'package:deensathi/features/tracker/presentation/controllers/tracker_controller.dart';
import 'package:deensathi/features/tracker/presentation/controllers/tracker_sync_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../support/fakes.dart';
import '../../support/memory_document_store.dart';

const _month = 'users/me/tracker/2027-02';
final _day1 = DateTime(2027, 2, 9);
final _day3 = DateTime(2027, 2, 11);

/// One phone: its own log, the shared account and server.
class _Phone {
  _Phone(this.container, this.repository, this.auth);

  final ProviderContainer container;
  final InMemoryTrackerRepository repository;
  final FakeAuthRepository auth;

  TrackerSyncController get sync =>
      container.read(trackerSyncProvider.notifier);
  TrackerSyncStatus get status => container.read(trackerSyncProvider);
  TrackerController get tracker =>
      container.read(trackerControllerProvider.notifier);
  Set<Tick> get ticks => repository.log.ticks;

  /// On today (day 3), sent at once instead of after the delay.
  Future<void> tick(TrackerItem item) async {
    await tracker.toggle(item);
    await sync.sendNow();
  }
}

void main() {
  late MemoryDocumentStore store;

  setUp(() => store = MemoryDocumentStore(FakeAuthRepository()));

  Future<_Phone> phone({
    Set<Tick> ticks = const {},
    bool isOn = true,
    String? email = 'rafi@example.com',
  }) async {
    final repository = InMemoryTrackerRepository(TrackerLog.of(ticks));
    final auth = FakeAuthRepository(currentUid: 'me')..googleEmail = email;
    final container = ProviderContainer(
      overrides: [
        ...await fixedDayOverrides(_day3, tracker: repository),
        authRepositoryProvider.overrideWithValue(auth),
        documentStoreProvider.overrideWithValue(store),
        remoteConfigSourceProvider.overrideWithValue(
          StaticRemoteConfigSource({
            ...AppFlags.defaultValues,
            FlagKeys.trackerSync: '$isOn',
          }),
        ),
      ],
    );
    addTearDown(container.dispose);
    return _Phone(container, repository, auth);
  }

  group('merging', () {
    final fast1 = (_day1, TrackerItem.fast);
    final isha1 = (_day1, TrackerItem.isha);
    final asr3 = (_day3, TrackerItem.asr);

    test('the online copy decides, except for what changed here', () {
      final online = OnlineTracker(session: 's', ticks: {fast1, isha1});
      final (log, sync) = online.mergeInto(
        TrackerLog.of({fast1, asr3, (_day3, TrackerItem.quran)}),
        TrackerSync(isOn: true, session: 's', changed: {isha1, asr3}),
      );
      // isha taken away here, asr ticked here, quran taken away elsewhere.
      expect(log.ticks, {fast1, asr3});
      expect(sync.changed, {isha1, asr3});
    });

    test('an unknown online copy only adds ticks', () {
      final online = OnlineTracker(session: 'new', ticks: {isha1});
      final (log, sync) = online.mergeInto(
        TrackerLog.of({fast1}),
        TrackerSync(isOn: true, session: 'old', changed: {isha1}),
      );
      expect(log.ticks, {fast1, isha1});
      expect(sync.session, 'new');
      expect(sync.changed, {fast1});
    });

    test('a tick changed again while sending still has to go', () {
      final sync = TrackerSync(isOn: true, changed: {fast1, asr3});
      final rest = sync.afterSending({
        fast1: true,
        asr3: true,
      }, TrackerLog.of({fast1}));
      expect(rest.changed, {asr3});
    });
  });

  test('nothing is read or sent until it is switched on', () async {
    final a = await phone(ticks: {(_day1, TrackerItem.fast)});
    await a.tick(TrackerItem.fajr);
    await a.sync.sync();
    await a.sync.syncIfOld();
    expect(store.commits, 0);
    expect(store.docs, isEmpty);
    expect(a.status, TrackerSyncStatus.off);
    expect(a.repository.sync.changed, isEmpty);
  });

  test('two phones share ticks and both can take them away', () async {
    final a = await phone(ticks: {(_day1, TrackerItem.fast)});
    final b = await phone(ticks: {(_day1, TrackerItem.isha)});
    (await a.sync.turnOn()).getOrThrow();
    expect(a.status, TrackerSyncStatus.synced);
    expect(store.docs[_month], {
      'ticks': {'09_fast': true},
    });
    expect(store.docs['users/me'], isNot(contains('displayName')));

    (await b.sync.turnOn()).getOrThrow();
    final both = {(_day1, TrackerItem.fast), (_day1, TrackerItem.isha)};
    expect(b.ticks, both);
    await a.sync.sync();
    expect(a.ticks, both);

    // The chosen day stays when another phone's ticks arrive.
    b.tracker.selectDay(1);
    await a.tick(TrackerItem.asr);
    await b.sync.sync();
    final shown = b.container.read(trackerControllerProvider);
    expect(shown.selectedDay, 1);
    expect(shown.log.ticks, {...both, (_day3, TrackerItem.asr)});

    b.tracker.selectDay(3);
    await b.tick(TrackerItem.asr); // takes it away
    await a.sync.sync();
    expect(a.ticks, both);
  });

  test('offline ticks wait and go later, others\' ticks stay', () async {
    final a = await phone();
    final b = await phone();
    await a.sync.turnOn();
    await b.sync.turnOn();
    store.nextFailure = const AppFailure(FailureType.noInternet);
    await a.tick(TrackerItem.fajr);
    expect(a.status, TrackerSyncStatus.waiting);
    await b.tick(TrackerItem.isha);
    await a.sync.syncIfOld(); // the app comes back
    expect(a.status, TrackerSyncStatus.synced);
    expect(a.ticks, {(_day3, TrackerItem.fajr), (_day3, TrackerItem.isha)});
    expect(a.repository.sync.changed, isEmpty);
    await b.sync.sync();
    expect(b.ticks, a.ticks);
  });

  test('several ticks go together a moment later', () async {
    final a = await phone();
    await a.sync.turnOn();
    final before = store.commits;
    await a.tracker.toggle(TrackerItem.fajr);
    await a.tracker.toggle(TrackerItem.dhuhr);
    await a.tracker.toggle(TrackerItem.fajr);
    expect(store.commits, before);
    await Future<void>.delayed(
      TrackerSyncController.sendDelay + const Duration(milliseconds: 200),
    );
    expect(store.commits, before + 1);
    expect(store.docs['users/me/tracker/2027-02'], {
      'ticks': {'11_dhuhr': true},
    });
  });

  test('a tick made while syncing isn\'t lost', () async {
    final a = await phone();
    await a.sync.turnOn();
    await a.tracker.toggle(TrackerItem.fajr);
    store.gate = Completer();
    final sending = a.sync.sendNow();
    await pumpEventQueue();
    await a.tracker.toggle(TrackerItem.fajr);
    await a.tracker.toggle(TrackerItem.isha);
    store.gate!.complete();
    store.gate = null;
    await sending;
    expect(a.repository.sync.changed, hasLength(2));
    await a.sync.sendNow();
    expect(store.docs[_month]!['ticks'], {'11_isha': true});
  });

  test('switching off deletes the online copy and stops the others', () async {
    final a = await phone(ticks: {(_day1, TrackerItem.fast)});
    final b = await phone();
    await a.sync.turnOn();
    await b.sync.turnOn();
    (await a.sync.turnOff()).getOrThrow();
    expect(store.docs.keys, ['users/me']);
    expect(store.docs['users/me']!['syncEnabled'], false);
    await b.sync.sync();
    expect(
      (a.status, b.status),
      (TrackerSyncStatus.off, TrackerSyncStatus.off),
    );
    expect(b.ticks, {(_day1, TrackerItem.fast)});
  });

  test('on again elsewhere: a phone that missed it loses nothing', () async {
    final a = await phone();
    final b = await phone();
    await a.sync.turnOn();
    await b.sync.turnOn();
    await b.tick(TrackerItem.isha); // never seen by a
    await a.sync.turnOff();
    await a.sync.turnOn();
    await b.sync.sync();
    expect(b.ticks, {(_day3, TrackerItem.isha)});
    await a.sync.sync();
    expect(a.ticks, b.ticks);
  });

  test('switching off while offline keeps it on; the switch and sign-in '
      'are needed to sync', () async {
    final a = await phone();
    await a.sync.turnOn();
    store.nextFailure = const AppFailure(FailureType.noInternet);
    expect(await a.sync.turnOff(), isA<Err<void>>());
    expect(a.repository.sync.isOn, isTrue);

    final commits = store.commits;
    final paused = await phone(isOn: false);
    paused.repository.sync = const TrackerSync(isOn: true);
    await paused.tick(TrackerItem.fajr);
    expect(store.commits, commits);
    expect(paused.repository.sync.changed, hasLength(1));
    final anonymous = await phone(email: null);
    anonymous.repository.sync = const TrackerSync(isOn: true);
    await anonymous.tick(TrackerItem.fajr);
    expect(store.commits, commits);
  });

  test('what sync remembers survives a restart, and goes when off', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: PrefsTrackerRepository.keys,
      ),
    );
    final repo = PrefsTrackerRepository(prefs);
    expect(repo.readSync().getOrThrow().isOn, isFalse);
    final sync = TrackerSync(
      isOn: true,
      session: 's',
      changed: {(_day1, TrackerItem.fast), (_day3, TrackerItem.isha)},
    );
    await repo.saveSync(sync);
    final read = repo.readSync().getOrThrow();
    expect((read.isOn, read.session), (true, 's'));
    expect(read.changed, sync.changed);
    await repo.saveSync(const TrackerSync());
    expect(prefs.keys, isEmpty);
  });
}
