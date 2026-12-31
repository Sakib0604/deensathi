import 'dart:async';

import 'package:deensathi/app/admin/admin_app.dart';
import 'package:deensathi/app/config/app_config.dart';
import 'package:deensathi/core/calendar/calendar_providers.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/firestore/firestore_document_store.dart';
import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/location/location_providers.dart';
import 'package:deensathi/features/admin/data/admin_providers.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/domain/repositories/staff_auth_repository.dart';
import 'package:deensathi/features/prayer_times/data/repositories/adhan_prayer_times_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'memory_document_store.dart';

class FakeStaffAuth implements StaffAuthRepository {
  FakeStaffAuth(this.staff);

  Staff? staff;
  Result<void> signInResult = const Ok(null);
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<Staff?> watch() async* {
    yield staff;
    await for (final _ in _changes.stream) {
      yield staff;
    }
  }

  @override
  Future<Result<void>> signIn() async => signInResult;

  @override
  Future<Result<void>> signOut() async {
    staff = null;
    _changes.add(null);
    return const Ok(null);
  }
}

Staff staffMember(StaffRole? role, {String uid = 'mod'}) =>
    Staff(uid: uid, label: 'helper@example.com', role: role);

Future<(MemoryDocumentStore, FakeStaffAuth)> pumpAdmin(
  WidgetTester tester,
  Staff? staff, {
  Size size = const Size(1280, 1400),
  Map<String, Map<String, Object?>> docs = const {},
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = MemoryDocumentStore(FakeAuthRepository(), isStaff: true);
  Map<String, Object?> report(String by, String? uid) => {
    'target': {
      'type': uid == null ? 'group' : 'member',
      'groupId': 'g1',
      'uid': ?uid,
    },
    'reason': 'name',
    'reporterUid': by,
    'createdAt': DateTime(2027),
    'status': 'open',
  };
  store.docs.addAll({
    ...docs,
    'groups/g1': groupDoc(
      members: {'owner': 'Owner', 'bela': 'Bad name', 'chad': 'Chad'},
      deadline: DateTime(2027, 3),
      name: 'Family',
    ),
    'inviteCodes/${'A' * 22}': {'groupId': 'g1'},
    'users/bela': userDoc('Bad name', groups: ['g1']),
    'reports/owner_g1_bela': report('owner', 'bela'),
    'reports/chad_g1_bela': report('chad', 'bela'),
    'reports/chad_g1_group': report('chad', null),
  });
  final auth = FakeStaffAuth(staff);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(
            flavor: AppFlavor.staging,
            apiBaseUrl: '',
            webBaseUrl: '',
          ),
        ),
        documentStoreProvider.overrideWithValue(store),
        staffAuthRepositoryProvider.overrideWithValue(auth),
        todayProvider.overrideWithValue(DateTime(2026, 12, 30)),
        districtsProvider.overrideWithValue(const [
          District(
            id: 'dhaka',
            nameEn: 'Dhaka',
            nameBn: 'ঢাকা',
            division: 'dhaka',
            latitude: 23.7115,
            longitude: 90.4111,
          ),
          District(
            id: 'bogura',
            nameEn: 'Bogura',
            nameBn: 'বগুড়া',
            division: 'rajshahi',
            latitude: 24.8466,
            longitude: 89.3773,
          ),
        ]),
        prayerCalculatorProvider.overrideWithValue(
          (location, settings) => AdhanPrayerTimesRepository(
            location: location,
            settings: settings,
          ),
        ),
      ],
      child: const AdminApp(),
    ),
  );
  await tester.pumpAndSettle();
  return (store, auth);
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}
