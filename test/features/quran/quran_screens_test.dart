import 'dart:io';

import 'package:deensathi/app/router/app_router.dart';
import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/features/quran/data/repositories/asset_quran_repository.dart';
import 'package:deensathi/features/quran/domain/entities/quran_entities.dart';
import 'package:deensathi/features/quran/domain/entities/quran_prefs.dart';
import 'package:deensathi/features/quran/domain/repositories/quran_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/fakes.dart';

class _App extends ConsumerWidget {
  const _App(this.locale);

  final Locale locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    routerConfig: ref.watch(appRouterProvider),
  );
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<InMemoryQuranPrefsRepository> _open(
  WidgetTester tester,
  String location, {
  String language = 'bn',
  QuranPrefs prefs = const QuranPrefs(),
  QuranRepository? repository,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final quranPrefs = InMemoryQuranPrefsRepository(prefs);
  final overrides = await tester.runAsync(
    () => fixedDayOverrides(DateTime(2026, 11, 29, 10), language: language),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...overrides!,
        ...quranOverrides(quranPrefs, repository: repository),
      ],
      child: _App(Locale(language)),
    ),
  );
  await _settle(tester);
  final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
  router.go(location);
  await _settle(tester);
  return quranPrefs;
}

void main() {
  testWidgets('web, offline: a surah not kept yet says so and can be retried', (
    tester,
  ) async {
    var isOnline = false;
    await _open(
      tester,
      '/quran/112',
      repository: AssetQuranRepository(
        loadString: (path) async => isOnline || path.endsWith('index.json')
            ? File(path).readAsStringSync()
            : throw Exception('offline'),
        unreadable: FailureType.noInternet,
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.textContaining('ইন্টারনেট সংযোগ নেই'), findsOneWidget);
    isOnline = true;
    await tester.tap(find.text('আবার চেষ্টা করুন'));
    await _settle(tester);
    expect(find.text('আল-ইখলাস'), findsWidgets);
  });

  testWidgets('list: search, para tab, empty bookmarks', (tester) async {
    await _open(tester, RoutePaths.quran);
    expect(find.text('আল-ফাতিহা'), findsOneWidget);
    expect(find.text('শেষ যেখানে পড়েছেন'), findsNothing);

    await tester.enterText(find.byType(TextFormField), 'কাহফ');
    await _settle(tester);
    expect(find.text('আল-কাহফ'), findsOneWidget);
    expect(find.text('আল-ফাতিহা'), findsNothing);

    await tester.enterText(find.byType(TextFormField), '');
    await tester.tap(find.text('পারা'));
    await _settle(tester);
    expect(find.text('পারা ২'), findsOneWidget);
    expect(find.textContaining('আল-বাকারা ১৪২'), findsOneWidget);

    await tester.tap(find.text('বুকমার্ক'));
    await _settle(tester);
    expect(find.textContaining('কোনো বুকমার্ক নেই'), findsOneWidget);
  });

  testWidgets('reader opens at Ayat al-Kursi and records progress', (
    tester,
  ) async {
    final prefs = await _open(tester, RoutePaths.surah(2, ayah: 255));
    expect(find.text('আল-বাকারা'), findsOneWidget);
    expect(find.text('২৫৫'), findsOneWidget);
    expect(find.text('১'), findsNothing, reason: 'built lazily from 255');
    expect(prefs.saved.lastRead, const AyahRef(2, 255));

    await tester.tap(find.byTooltip('আয়াতটি বুকমার্ক করুন').first);
    await _settle(tester);
    expect(prefs.saved.bookmarks, [const AyahRef(2, 255)]);

    await tester.tap(find.text('অনুবাদ'));
    await _settle(tester);
    expect(prefs.saved.showTranslation, isFalse);
  });

  testWidgets('footnotes open on demand, bold rendered', (tester) async {
    await _open(tester, RoutePaths.surah(1));
    await tester.tap(find.text('টীকা').first);
    await _settle(tester);
    expect(
      find.textContaining('সূরার নাম ও কিছু বৈশিষ্ট্য', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('<b>', findRichText: true), findsNothing);
  });

  testWidgets('settings sheet switches translation and text size', (
    tester,
  ) async {
    final prefs = await _open(tester, RoutePaths.surah(1), language: 'en');
    expect(find.textContaining('In the name of Allāh'), findsOneWidget);

    await tester.tap(find.byTooltip('Text size and translation'));
    await _settle(tester);
    await tester.tap(find.text('Rowwad Translation Center'));
    await tester.tap(find.text('Larger'));
    await _settle(tester);
    expect(prefs.saved.translationKey, 'bengali_rwwad');
    expect(prefs.saved.textScale, greaterThan(1));
  });

  testWidgets('continue card opens where you left off', (tester) async {
    await _open(
      tester,
      RoutePaths.quran,
      prefs: const QuranPrefs(lastRead: AyahRef(36, 12)),
    );
    expect(find.text('ইয়াসীন · আয়াত ১২'), findsOneWidget);
    await tester.tap(find.text('চালিয়ে যান'));
    await _settle(tester);
    expect(find.text('১২'), findsOneWidget);
  });

  testWidgets('a page link opens the reader where that page begins', (
    tester,
  ) async {
    await _open(tester, RoutePaths.quranPage(22)); // juz 2: Al-Baqara 142
    expect(find.text('আল-বাকারা'), findsOneWidget);
    expect(find.text('১৪২'), findsOneWidget);
  });
}
