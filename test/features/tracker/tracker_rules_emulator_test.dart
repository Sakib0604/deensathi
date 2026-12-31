import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/document_store.dart';
import 'package:deensathi/features/group_khatm/data/repositories/firestore_group_khatm_repository.dart';
import 'package:deensathi/features/tracker/data/repositories/firestore_tracker_sync_repository.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_log.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_document_store.dart';

/// The app's real tracker writes against the real security rules.
void main() {
  final skip = EmulatorDocumentStore.host == null
      ? 'needs the Firestore emulator (firebase/test/run.sh)'
      : null;

  group('tracker sync against firestore.rules', skip: skip, () {
    const admin = EmulatorDocumentStore(null);
    const store = EmulatorDocumentStore('me');
    const sync = FirestoreTrackerSyncRepository(store);
    const groups = FirestoreGroupKhatmRepository(store);

    setUp(() async {
      await EmulatorDocumentStore.clear();
      await admin.commit([
        const DocCreate('config/flags', {
          'feature_group_khatm': true,
          'feature_tracker_sync': true,
          'emergency_online_off': false,
        }),
      ]);
    });

    test('two whole months, changed and stopped', () async {
      (await sync.turnOff('me')).getOrThrow(); // nothing there yet
      expect((await sync.read('me')).getOrThrow(), isNull);
      (await sync.turnOn('me')).getOrThrow();
      final all = {
        for (var d = 0; d < 59; d++)
          for (final item in TrackerItem.values)
            (DateTime(2027, 2, 1 + d), item): true,
      };
      (await sync.send('me', all)).getOrThrow();
      final online = (await sync.read('me')).getOrThrow()!;
      expect(online.ticks, all.keys.toSet());

      final first = all.keys.first;
      (await sync.send('me', {first: false})).getOrThrow();
      (await sync.turnOn('me')).getOrThrow(); // from a second phone
      final later = (await sync.read('me')).getOrThrow()!;
      expect(later.session, online.session);
      expect(later.ticks, all.keys.toSet()..remove(first));

      (await sync.turnOff('me')).getOrThrow();
      expect((await sync.read('me')).getOrThrow(), isNull);
      expect(await admin.list('users/me/tracker'), isEmpty);
      expect(await sync.send('me', {first: true}), isA<Err<void>>());
      (await sync.turnOn('me')).getOrThrow();
      final again = (await sync.read('me')).getOrThrow()!;
      expect(again.ticks, isEmpty);
      expect(again.session, isNot(online.session));
    });

    test('with a group name before or after; the account can go', () async {
      (await sync.turnOn('me')).getOrThrow();
      (await groups.saveDisplayName('me', 'রাফি')).getOrThrow();
      expect((await groups.profile('me')).getOrThrow()!.displayName, 'রাফি');
      (await sync.turnOff('me')).getOrThrow();
      (await sync.turnOn('me')).getOrThrow();
      (await sync.turnOff('me')).getOrThrow();
      (await groups.deleteProfile('me')).getOrThrow();
      expect(await admin.get('users/me'), isNull);
    });
  });
}
