import 'package:deensathi/app/router/app_router.dart';
import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/auth/auth_providers.dart';
import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/firestore/firestore_document_store.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/theme/app_theme.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_log.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/memory_document_store.dart';

typedef _Opened = ({
  FakeAuthRepository auth,
  MemoryDocumentStore store,
  InMemoryTrackerRepository tracker,
});

Future<_Opened> _open(
  WidgetTester tester, {
  String? uid,
  String? otherUid,
  bool canSignIn = true,
  bool canSync = true,
  Map<String, Map<String, Object?>> docs = const {},
  String route = RoutePaths.settingsAccount,
  String language = 'bn',
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = FakeAuthRepository(currentUid: uid)..otherUid = otherUid;
  final store = MemoryDocumentStore(auth)..docs.addAll(docs);
  final tracker = InMemoryTrackerRepository(
    TrackerLog.of({(DateTime(2027, 2, 9), TrackerItem.fast)}),
  );
  final overrides = await tester.runAsync(
    () => fixedDayOverrides(
      DateTime(2027, 2, 11, 12),
      language: language,
      tracker: tracker,
    ),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...overrides!,
        authRepositoryProvider.overrideWithValue(auth),
        documentStoreProvider.overrideWithValue(store),
        remoteConfigSourceProvider.overrideWithValue(
          StaticRemoteConfigSource({
            ...AppFlags.defaultValues,
            FlagKeys.googleSignIn: '$canSignIn',
            FlagKeys.trackerSync: '$canSync',
          }),
        ),
      ],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: ref.watch(appRouterProvider),
          locale: Locale(language),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  ).read(appRouterProvider).go(route);
  await _settle(tester);
  return (auth: auth, store: store, tracker: tracker);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settle(tester);
}

void main() {
  testWidgets('sign in, switch sync on, off, and sign out', (tester) async {
    final (:auth, :store, :tracker) = await _open(tester);
    expect(find.text('ট্র্যাকার সিঙ্ক'), findsNothing);
    await _tap(tester, find.text('Google দিয়ে এগিয়ে যান'));
    expect(find.text('rafi@example.com'), findsOneWidget);
    // Signing in alone puts nothing online.
    expect(store.docs, isEmpty);
    expect(find.text('বন্ধ · তথ্য শুধু এই ফোনে'), findsOneWidget);

    await _tap(tester, find.byType(Switch));
    expect(find.textContaining('অনলাইনে জমা হবে'), findsOneWidget);
    await _tap(tester, find.text('বাতিল'));
    expect(store.docs, isEmpty);

    await _tap(tester, find.byType(Switch));
    await _tap(tester, find.text('চালু করুন'));
    expect(find.text('সব সিঙ্ক হয়েছে'), findsOneWidget);
    expect(store.docs['users/me/tracker/2027-02'], isNotNull);
    expect('${store.docs}', isNot(contains('example.com')));

    await _tap(tester, find.byType(Switch));
    await _tap(tester, find.text('বন্ধ করুন'));
    expect(store.docs.keys, ['users/me']);
    expect(tracker.log.ticks, hasLength(1));

    await _tap(tester, find.text('সাইন আউট'));
    await _tap(tester, find.text('সাইন আউট').last);
    expect(auth.currentUid, isNull);
    expect(find.text('rafi@example.com'), findsNothing);
  });

  testWidgets('moving to the account of another phone', (tester) async {
    final docs = {
      'users/old': userDoc('রাফি', groups: ['fam']),
      'users/mine': userDoc('রাফি'),
    };
    final o = await _open(tester, uid: 'old', otherUid: 'mine', docs: docs);
    await _tap(tester, find.text('Google দিয়ে এগিয়ে যান'));
    expect(
      find.textContaining('আগে এই ফোনের গ্রুপগুলো ছাড়ুন'),
      findsOneWidget,
    );
    expect((o.auth.currentUid, o.store.docs.length), ('old', 2));

    o.store.docs['users/old'] = userDoc('রাফি');
    await _tap(tester, find.text('Google দিয়ে এগিয়ে যান'));
    expect(o.auth.currentUid, 'mine');
    expect(o.store.docs.keys, ['users/mine']);
  });

  testWidgets('closing the sign-in says nothing; a failure does', (
    tester,
  ) async {
    final o = await _open(tester);
    o.auth.failure = const AppFailure(FailureType.cancelled);
    await _tap(tester, find.text('Google দিয়ে এগিয়ে যান'));
    expect(find.byType(SnackBar), findsNothing);
    o.auth.failure = const AppFailure(FailureType.noInternet);
    await _tap(tester, find.text('Google দিয়ে এগিয়ে যান'));
    expect(find.textContaining('সাইন ইন হয়নি'), findsOneWidget);
  });

  testWidgets('deleting the account deletes the online tracker', (
    tester,
  ) async {
    final o = await _open(tester);
    await _tap(tester, find.text('Google দিয়ে এগিয়ে যান'));
    await _tap(tester, find.byType(Switch));
    await _tap(tester, find.text('চালু করুন'));
    await _tap(tester, find.text('অ্যাকাউন্ট মুছুন'));
    await _tap(tester, find.text('অ্যাকাউন্ট মুছুন').last);
    expect(find.text('অ্যাকাউন্ট মুছে গেছে'), findsOneWidget);
    expect(o.auth.currentUid, isNull);
    expect(o.store.docs, isEmpty);
    expect(o.tracker.sync.isOn, isFalse);
    expect(o.tracker.log.ticks, hasLength(1));
  });

  testWidgets('switched off: no sign-in is offered', (tester) async {
    await _open(tester, canSignIn: false, canSync: false);
    expect(find.text('Google দিয়ে এগিয়ে যান'), findsNothing);
    expect(find.textContaining('কোনো অনলাইন অ্যাকাউন্ট নেই'), findsOneWidget);
  });

  testWidgets('More leads here', (tester) async {
    await _open(tester, route: RoutePaths.more);
    await _tap(tester, find.text('অ্যাকাউন্ট ও সিঙ্ক'));
    expect(find.text('Google দিয়ে এগিয়ে যান'), findsOneWidget);
  });

  // Overflows fail the test by themselves.
  for (final language in ['bn', 'en']) {
    testWidgets('fits a small phone at 200% text: $language', (tester) async {
      await _open(
        tester,
        language: language,
        size: const Size(360, 640),
        textScale: 2,
      );
      await _tap(tester, find.textContaining('Google').last);
      await _tap(tester, find.byType(Switch));
      await tester.tapAt(const Offset(10, 10));
      await _settle(tester);
    });
  }
}
