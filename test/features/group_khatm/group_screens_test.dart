import 'package:deensathi/app/router/app_router.dart';
import 'package:deensathi/app/router/route_paths.dart';
import 'package:deensathi/core/auth/auth_providers.dart';
import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/firestore/firestore_document_store.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';
import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/widgets/app_button.dart';
import 'package:deensathi/core/widgets/choice_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/memory_document_store.dart';

class _App extends ConsumerWidget {
  const _App(this.locale, this.textScale);

  final Locale locale;
  final double textScale;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    routerConfig: ref.watch(appRouterProvider),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
  );
}

final _now = DateTime(2027, 2, 9, 15);
final _deadline = DateTime(2027, 2, 20); // the 19th is the last day

Future<void> _settle(WidgetTester tester) async {
  // The clock stream never closes, so pump frames instead of settling.
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Opens the app at [route] with the group switch on.
Future<MemoryDocumentStore> _open(
  WidgetTester tester,
  String route, {
  String? uid = 'me',
  Map<String, Map<String, Object?>> docs = const {},
  bool isOn = true,
  String language = 'bn',
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = FakeAuthRepository(currentUid: uid);
  final store = MemoryDocumentStore(auth)..docs.addAll(docs);
  final overrides = await tester.runAsync(
    () => fixedDayOverrides(_now, language: language),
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
            FlagKeys.groupKhatm: '$isOn',
          }),
        ),
      ],
      child: _App(Locale(language), textScale),
    ),
  );
  await tester.pump();
  ProviderScope.containerOf(
    tester.element(find.byType(_App)),
  ).read(appRouterProvider).go(route);
  await _settle(tester);
  return store;
}

/// Scrolls the page until [finder] is built (long pages build lazily).
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  for (final dy in [-250.0, 250.0]) {
    for (var i = 0; i < 6 && finder.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView).first, Offset(0, dy));
      await tester.pump(const Duration(milliseconds: 300));
    }
  }
}

/// [text] is on the page, wherever it is scrolled to.
Future<void> _expectText(WidgetTester tester, String text) async {
  await _reveal(tester, find.text(text));
  expect(find.text(text), findsWidgets);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) await _reveal(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settle(tester);
}

const _five = {
  'amma': 'আম্মু',
  'me': 'রাফি',
  'abba': 'আব্বু হাসান',
  'apu': 'আপু',
  'bhai': 'ভাইয়া',
};

/// 1–2 read, 19–20 mine, 21 taken, the rest free.
Map<String, Map<String, Object?>> _family({
  String owner = 'amma',
  String splitMode = 'choose',
  String status = 'active',
  Map<int, (String, String)>? juz,
}) => {
  'users/me': userDoc(
    'রাফি',
    groups: ['fam'],
    owned: [if (owner == 'me') 'fam'],
  ),
  for (final uid in ['amma', 'abba', 'apu', 'bhai'])
    'users/$uid': userDoc(uid, groups: ['fam']),
  'groups/fam': groupDoc(
    members: _five,
    ownerUid: owner,
    deadline: _deadline,
    splitMode: splitMode,
    status: status,
    juz:
        juz ??
        const {
          1: ('amma', 'done'),
          2: ('left', 'done'),
          19: ('me', 'claimed'),
          20: ('me', 'claimed'),
          21: ('abba', 'claimed'),
        },
  ),
  'inviteCodes/${'A' * 22}': {'groupId': 'fam'},
};

Finder _juz(String label) => find.bySemanticsLabel(label);

void main() {
  testWidgets('switched off: every group screen shows the off message', (
    tester,
  ) async {
    await _open(tester, RoutePaths.groups, isOn: false);
    expect(find.text('এই ফিচার এখন বন্ধ আছে'), findsOneWidget);
    for (final route in [
      RoutePaths.groupNew,
      RoutePaths.groupJoin,
      RoutePaths.group('fam'),
      RoutePaths.groupSettings('fam'),
    ]) {
      ProviderScope.containerOf(
        tester.element(find.byType(_App)),
      ).read(appRouterProvider).go(route);
      await _settle(tester);
      expect(find.text('এই ফিচার এখন বন্ধ আছে'), findsOneWidget, reason: route);
    }
  });

  testWidgets('a new user: intro, new group, name sheet, group', (
    tester,
  ) async {
    final store = await _open(tester, RoutePaths.more, uid: null);
    await _tap(tester, find.text('গ্রুপ খতম'));
    expect(find.text('একসাথে কুরআন খতম করুন'), findsOneWidget);
    expect(store.auth.currentUid, isNull, reason: 'only looking');

    await _tap(tester, find.text('নতুন গ্রুপ বানান'));
    // No name yet: explained, nothing sent.
    await _tap(tester, find.text('গ্রুপ বানান'));
    expect(find.text('সর্বোচ্চ ৬০ অক্ষরের একটি নাম লিখুন।'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '  আমাদের   পরিবার ');
    await _tap(tester, find.text('সমান ভাগ'));
    await _tap(tester, find.text('গ্রুপ বানান'));

    expect(find.text('গ্রুপে আপনাকে কী নামে দেখাবে?'), findsOneWidget);
    await _tap(tester, find.text('এগিয়ে যান'));
    expect(find.text('সর্বোচ্চ ৪০ অক্ষরের একটি নাম লিখুন।'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'রাফি');
    await _tap(tester, find.text('এগিয়ে যান'));

    expect(find.text('০ / ৩০ পারা সম্পন্ন'), findsOneWidget);
    expect(find.text('আমাদের পরিবার'), findsOneWidget);
    await _reveal(tester, find.text('রাফি (আমি)'));
    expect(find.text('রাফি (আমি)'), findsOneWidget);
    expect(store.docs['users/me']!['displayName'], 'রাফি');

    // Back goes to the list, not to the form.
    await _tap(tester, find.byTooltip('পিছনে'));
    expect(find.text('০ / ৩০'), findsOneWidget);
    expect(find.text('গ্রুপে আপনার নাম'), findsOneWidget);
  });

  testWidgets('closing the name sheet creates nothing', (tester) async {
    final store = await _open(tester, RoutePaths.groupNew, uid: null);
    await tester.enterText(find.byType(TextField), 'পরিবার');
    await _tap(tester, find.text('গ্রুপ বানান'));
    await tester.tapAt(const Offset(10, 10));
    await _settle(tester);
    expect(store.commits, 0);
    expect(find.text('গ্রুপ বানান'), findsOneWidget);
  });

  testWidgets('the name sheet reports a failed connection', (tester) async {
    final store = await _open(tester, RoutePaths.groupNew, uid: null);
    (store.auth as FakeAuthRepository).failure = const AppFailure(
      FailureType.noInternet,
    );
    await tester.enterText(find.byType(TextField), 'পরিবার');
    await _tap(tester, find.text('গ্রুপ বানান'));
    await tester.enterText(find.byType(TextField).last, 'রাফি');
    await _tap(tester, find.text('এগিয়ে যান'));
    expect(
      find.text('ইন্টারনেট সংযোগ নেই। সংযোগ দেখে আবার চেষ্টা করুন।'),
      findsOneWidget,
    );
  });

  testWidgets('the list: progress, and a group that is gone', (tester) async {
    final docs = _family();
    docs['users/me'] = userDoc('রাফি', groups: ['fam', 'gone']);
    final store = await _open(tester, RoutePaths.groups, docs: docs);
    expect(find.text('৫ জন সদস্য · আর ১০ দিন'), findsOneWidget);
    expect(find.text('২ / ৩০'), findsOneWidget);
    expect(find.text('এই গ্রুপটি আপনার জন্য আর খোলা নেই।'), findsOneWidget);
    await _tap(tester, find.text('তালিকা থেকে সরান'));
    expect(find.text('এই গ্রুপটি আপনার জন্য আর খোলা নেই।'), findsNothing);
    expect(store.docs['users/me']!['groupIds'], ['fam']);
  });

  testWidgets('a blocked user can only look and leave', (tester) async {
    final docs = _family();
    docs['users/me'] = userDoc('রাফি', groups: ['fam'], blocked: true);
    await _open(tester, RoutePaths.groups, docs: docs);
    expect(find.textContaining('বানাতে বা যোগ দিতে পারবেন না'), findsOneWidget);
    await _tap(tester, find.text('নতুন গ্রুপ বানান'));
    expect(find.text('গ্রুপ বানান'), findsNothing);
  });

  testWidgets('joining: wrong code, pasted code, then the group', (
    tester,
  ) async {
    final docs = _family();
    docs['users/me'] = userDoc('রাফি');
    (docs['groups/fam']!['members']! as Map).remove('me');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => call.method == 'Clipboard.getData'
          ? {'text': ' ${'A' * 22}\n'}
          : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final store = await _open(tester, RoutePaths.groupJoin, docs: docs);
    await tester.enterText(find.byType(TextField), 'B' * 22);
    await _tap(tester, find.text('যোগ দিন'));
    expect(find.textContaining('কোডটি কাজ করছে না'), findsOneWidget);

    await _tap(tester, find.text('পেস্ট করুন'));
    expect(find.textContaining('কোডটি কাজ করছে না'), findsNothing);
    // A full group is refused by the server.
    store.nextFailure = const AppFailure(FailureType.forbidden);
    await _tap(tester, find.text('যোগ দিন'));
    expect(find.textContaining('গ্রুপটি ভরে গেছে বা বন্ধ'), findsOneWidget);

    await _tap(tester, find.text('যোগ দিন'));
    await _reveal(tester, find.text('রাফি (আমি)'));
    expect(find.text('রাফি (আমি)'), findsOneWidget);
    expect(store.docs['users/me']!['groupIds'], ['fam']);
  });

  testWidgets('a member takes, finishes, undoes and gives back a juz', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final store = await _open(tester, RoutePaths.group('fam'), docs: _family());
    await _expectText(tester, '২ / ৩০ পারা সম্পন্ন');
    await _expectText(tester, 'আপনার পারা: ১৯, ২০');
    // Read by someone who has left: still counted, no name.
    expect(_juz('পারা ২, সম্পন্ন, সম্পন্ন'), findsOneWidget);

    await _tap(tester, _juz('পারা ৫, খালি'));
    await _expectText(tester, 'এখনো কেউ নেয়নি');
    expect(find.text('কোনো সদস্যকে দিন'), findsNothing, reason: 'owner only');
    await _tap(tester, find.text('আমি পড়ব'));
    await _expectText(tester, 'আপনার পারা: ৫, ১৯, ২০');

    await _tap(tester, find.text('পারা ৫ শেষ'));
    await _expectText(tester, '৩ / ৩০ পারা সম্পন্ন');
    await _tap(tester, _juz('পারা ৫, আমি, সম্পন্ন'));
    await _tap(tester, find.text('এখনো পড়া হয়নি'));
    await _tap(tester, _juz('পারা ৫, আমি'));
    await _tap(tester, find.text('পারাটি ছেড়ে দিন'));
    await _expectText(tester, 'আপনার পারা: ১৯, ২০');

    // Someone else's juz can only be looked at.
    await _tap(tester, _juz('পারা ২১, আব্বু হাসান'));
    await _expectText(tester, 'আব্বু হাসান পড়ছেন');
    expect(find.text('ফিরিয়ে নিন'), findsNothing);
    expect(store.commits, 4);
    semantics.dispose();
  });

  testWidgets('someone else was faster: a message and the newest state', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final store = await _open(tester, RoutePaths.group('fam'), docs: _family());
    await _tap(tester, _juz('পারা ৫, খালি'));
    (store.docs['groups/fam']!['juz']! as Map)['5'] = {
      'uid': 'apu',
      'status': 'claimed',
    };
    store.nextFailure = const AppFailure(FailureType.forbidden);
    await _tap(tester, find.text('আমি পড়ব'));
    expect(find.textContaining('এর মধ্যে গ্রুপে পরিবর্তন'), findsWidgets);
    semantics.dispose();
  });

  testWidgets('the owner splits, assigns, removes and replaces the code', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final store = await _open(
      tester,
      RoutePaths.group('fam'),
      docs: _family(owner: 'me', splitMode: 'even'),
    );
    await _tap(tester, _juz('পারা ৫, খালি'));
    await _tap(tester, find.text('কোনো সদস্যকে দিন'));
    await _tap(tester, find.text('আপু').last);
    expect(_juz('পারা ৫, আপু'), findsOneWidget);

    await _tap(tester, find.text('এখন সমান ভাগ করুন'));
    expect(find.textContaining('৫ জন সদস্যের মধ্যে'), findsOneWidget);
    await _tap(tester, find.text('এখন সমান ভাগ করুন').last);
    expect(find.textContaining('সবাই যোগ দিয়েছেন?'), findsNothing);
    await _expectText(tester, '২ / ৩০ পারা সম্পন্ন');

    await _tap(tester, find.text('ভাইয়া').last);
    await _tap(tester, find.text('গ্রুপ থেকে বাদ দিন'));
    await _tap(tester, find.text('গ্রুপ থেকে বাদ দিন').last);
    await _expectText(tester, '৪ জন সদস্য · আর ১০ দিন');
    expect(store.docs['groups/fam']!['inviteCode'], isNot('A' * 22));

    await _tap(tester, find.byTooltip('আমন্ত্রণ'));
    final code = store.docs['groups/fam']!['inviteCode']! as String;
    expect(find.text(code), findsOneWidget);
    await _tap(tester, find.text('নতুন কোড বানান'));
    await _tap(tester, find.text('নতুন কোড বানান').last);
    await _expectText(tester, 'নতুন কোড তৈরি');
    semantics.dispose();
  });

  testWidgets('copying the code; a browser may refuse', (tester) async {
    var refuses = false;
    final copied = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method != 'Clipboard.setData') return null;
        if (refuses) throw PlatformException(code: 'copy_fail');
        copied.add((call.arguments as Map)['text']);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _open(tester, RoutePaths.group('fam'), docs: _family());
    await _tap(tester, find.byTooltip('আমন্ত্রণ'));
    await _tap(tester, find.text('আমন্ত্রণ লিংক কপি করুন'));
    expect(copied, ['https://deen-sathi-staging.web.app/join/${'A' * 22}']);
    copied.clear();
    await _tap(tester, find.byTooltip('আমন্ত্রণ'));
    await _tap(tester, find.text('কোড কপি করুন'));
    expect(copied, ['A' * 22]);
    // Readable: not the colour of the bar behind it.
    final message = tester.widget<Text>(find.text('কোড কপি হয়েছে').first);
    expect(message.style!.color, AppColors.onPrimary);

    refuses = true;
    await _tap(tester, find.byTooltip('আমন্ত্রণ'));
    await _tap(tester, find.text('কোড কপি করুন'));
    expect(find.textContaining('কপি করা গেল না'), findsWidgets);
  });

  testWidgets('settings: renamed, and no limit below the members', (
    tester,
  ) async {
    final docs = _family(owner: 'me');
    for (var i = 0; i < 4; i++) {
      (docs['groups/fam']!['members']! as Map)['x$i'] = {
        'name': 'X$i',
        'joinedAt': DateTime(2026, 12, 20),
      };
    }
    final store = await _open(tester, RoutePaths.group('fam'), docs: docs);
    await _tap(tester, find.byTooltip('আরও অপশন'));
    await _tap(tester, find.text('গ্রুপের সেটিংস'));
    await _expectText(tester, 'এখনকার তারিখই থাকুক');
    expect(find.textContaining('১৯ ফেব্রু'), findsWidgets);
    expect(find.text('৫'), findsNothing, reason: '9 members already');
    await tester.enterText(find.byType(TextField), 'নতুন নাম');
    await _tap(tester, find.text('সংরক্ষণ করুন'));
    await _expectText(tester, 'নতুন নাম');
    expect(store.docs['groups/fam']!['deadline'], _deadline);
  });

  testWidgets('leaving asks first, then returns to the list', (tester) async {
    final store = await _open(tester, RoutePaths.groups, docs: _family());
    await _tap(tester, find.text('আমাদের পরিবার'));
    await _tap(tester, find.byTooltip('আরও অপশন'));
    expect(find.text('গ্রুপ মুছুন'), findsNothing, reason: 'owner only');
    await _tap(tester, find.text('গ্রুপ ছাড়ুন'));
    await _tap(tester, find.text('বাতিল'));
    expect(store.commits, 0);

    await _tap(tester, find.byTooltip('আরও অপশন'));
    await _tap(tester, find.text('গ্রুপ ছাড়ুন'));
    await _tap(tester, find.text('গ্রুপ ছাড়ুন').last);
    await _expectText(tester, 'একসাথে কুরআন খতম করুন');
    expect(find.text('এই গ্রুপটি আপনার জন্য আর খোলা নেই।'), findsNothing);
  });

  testWidgets('complete: the owner starts another khatm', (tester) async {
    await _open(
      tester,
      RoutePaths.group('fam'),
      docs: _family(
        owner: 'me',
        status: 'completed',
        juz: {for (var n = 1; n <= 30; n++) n: ('amma', 'done')},
      ),
    );
    await _expectText(tester, 'আলহামদুলিল্লাহ, খতম সম্পন্ন হয়েছে');
    await _tap(tester, find.text('আরেকটি খতম শুরু করুন'));
    await _tap(tester, find.text('১০ দিন'));
    await _expectText(tester, '০ / ৩০ পারা সম্পন্ন');
    await _expectText(tester, 'গ্রুপের অগ্রগতি · খতম ২');
  });

  testWidgets('archived: nothing can be changed', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(
      tester,
      RoutePaths.group('fam'),
      docs: _family(owner: 'me', status: 'archived'),
    );
    expect(find.textContaining('আর্কাইভ করা হয়েছে'), findsOneWidget);
    expect(find.byTooltip('আমন্ত্রণ'), findsNothing);
    await _tap(tester, _juz('পারা ৫, খালি'));
    expect(find.text('আমি পড়ব'), findsNothing);
    semantics.dispose();
  });

  testWidgets('a member reports another member, with a reason', (tester) async {
    final store = await _open(tester, RoutePaths.group('fam'), docs: _family());
    await _tap(tester, find.text('রাফি (আমি)'));
    expect(find.text('রিপোর্ট করুন'), findsNothing, reason: 'not oneself');

    await _tap(tester, find.text('ভাইয়া'));
    expect(find.text('গ্রুপ থেকে বাদ দিন'), findsNothing);
    await _tap(tester, find.text('রিপোর্ট করুন'));
    expect(find.text('ভাইয়া সম্পর্কে রিপোর্ট'), findsOneWidget);
    await _tap(tester, find.text('রিপোর্ট পাঠান'));
    expect(store.commits, 0, reason: 'needs a reason first');
    await _tap(tester, find.text('খারাপ আচরণ'));
    await _tap(tester, find.text('রিপোর্ট পাঠান'));
    expect(find.textContaining('রিপোর্ট পাঠানো হয়েছে'), findsWidgets);
    final report = store.docs['reports/me_fam_bhai']!;
    expect(report['reason'], 'behaviour');
    expect(report['target'], {
      'type': 'member',
      'groupId': 'fam',
      'uid': 'bhai',
    });
  });

  testWidgets('reporting the group; closing sends nothing; refused twice', (
    tester,
  ) async {
    final store = await _open(
      tester,
      RoutePaths.group('fam'),
      docs: _family(status: 'archived'),
    );
    Future<void> openSheet() async {
      await _tap(tester, find.byIcon(Icons.more_horiz_rounded));
      await _tap(tester, find.text('গ্রুপ রিপোর্ট করুন'));
      await _tap(tester, find.text('আপত্তিকর নাম'));
    }

    await openSheet();
    await tester.tapAt(const Offset(10, 10));
    await _settle(tester);
    expect(store.commits, 0);

    await openSheet();
    await _tap(tester, find.text('রিপোর্ট পাঠান'));
    expect(store.docs['reports/me_fam_group']!['target'], {
      'type': 'group',
      'groupId': 'fam',
    });

    store.nextFailure = const AppFailure(FailureType.forbidden);
    await openSheet();
    await _tap(tester, find.text('রিপোর্ট পাঠান'));
    expect(find.textContaining('হয়তো আগেই রিপোর্ট করেছেন'), findsWidgets);
  });

  testWidgets('who can report what: owner and blocked user', (tester) async {
    await _open(tester, RoutePaths.group('fam'), docs: _family(owner: 'me'));
    await _tap(tester, find.byIcon(Icons.more_horiz_rounded));
    expect(find.text('গ্রুপ রিপোর্ট করুন'), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await _settle(tester);
    await _tap(tester, find.text('ভাইয়া'));
    expect(find.text('রিপোর্ট করুন'), findsOneWidget);
    expect(find.text('গ্রুপ থেকে বাদ দিন'), findsOneWidget);
  });

  testWidgets('hiding a member: everywhere, only here, and back', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final store = await _open(tester, RoutePaths.group('fam'), docs: _family());
    expect(_juz('পারা ২১, আব্বু হাসান'), findsOneWidget);
    await _tap(tester, find.text('আব্বু হাসান'));
    await _tap(tester, find.text('নাম লুকান'));
    expect(find.text('আব্বু হাসান'), findsNothing);
    expect(store.commits, 0, reason: 'nothing goes to the server');
    await _tap(tester, _juz('পারা ২১, লুকানো সদস্য'));
    expect(find.textContaining('আব্বু'), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await _settle(tester);

    await _tap(tester, find.text('লুকানো সদস্য'));
    await _tap(tester, find.text('নাম দেখান'));
    await _expectText(tester, 'আব্বু হাসান');
    expect(find.text('লুকানো সদস্য'), findsNothing);
    semantics.dispose();
  });

  testWidgets('an invite link fills in the code and waits for Join', (
    tester,
  ) async {
    final docs = _family();
    docs['users/me'] = userDoc('রাফি');
    final store = await _open(
      tester,
      '${RoutePaths.invitePrefix}${'A' * 22}',
      docs: docs,
    );
    expect(find.text('A' * 22), findsOneWidget);
    expect(store.commits, 0, reason: 'opening a link joins nothing');
    await _tap(tester, find.text('যোগ দিন'));
    await _expectText(tester, 'আমাদের পরিবার');
    expect(store.docs['users/me']!['groupIds'], ['fam']);
  });

  testWidgets('delete the account from Settings, with the switch off', (
    tester,
  ) async {
    final store = await _open(
      tester,
      RoutePaths.settings,
      docs: _family(),
      isOn: false,
    );
    await _tap(tester, find.text('অ্যাকাউন্ট'));
    expect(find.text('রাফি'), findsOneWidget);
    expect(find.text('১টি গ্রুপে আছেন'), findsOneWidget);

    await _tap(tester, find.text('অ্যাকাউন্ট মুছুন'));
    await _tap(tester, find.text('বাতিল'));
    expect(store.commits, 0);

    await _tap(tester, find.text('অ্যাকাউন্ট মুছুন'));
    await _tap(tester, find.text('অ্যাকাউন্ট মুছুন').last);
    expect(find.text('অ্যাকাউন্ট মুছে গেছে'), findsOneWidget);
    expect(find.textContaining('কোনো অনলাইন অ্যাকাউন্ট নেই'), findsOneWidget);
    expect(find.text('অ্যাকাউন্ট মুছুন'), findsNothing);
    expect(store.docs.keys, isNot(contains('users/me')));
  });

  testWidgets('deleting while offline or blocked says what is left', (
    tester,
  ) async {
    Future<void> delete() async {
      await _tap(tester, find.text('অ্যাকাউন্ট মুছুন'));
      await _tap(tester, find.text('অ্যাকাউন্ট মুছুন').last);
    }

    final docs = _family();
    docs['users/me'] = userDoc('রাফি', blocked: true);
    final store = await _open(tester, RoutePaths.settingsAccount, docs: docs);
    store.nextFailure = const AppFailure(FailureType.noInternet);
    await delete();
    expect(find.textContaining('সবকিছু মোছা যায়নি'), findsOneWidget);
    store.nextFailure = const AppFailure(FailureType.forbidden);
    await delete();
    expect(find.textContaining('অ্যাকাউন্টটি ব্লক করা'), findsOneWidget);
    expect(find.text('অ্যাকাউন্ট মুছুন'), findsOneWidget);
  });

  testWidgets('a blocked user has nothing to report with', (tester) async {
    final docs = _family();
    docs['users/me'] = userDoc('রাফি', groups: ['fam'], blocked: true);
    await _open(tester, RoutePaths.group('fam'), docs: docs);
    await _tap(tester, find.byIcon(Icons.more_horiz_rounded));
    expect(find.text('গ্রুপ রিপোর্ট করুন'), findsNothing);
    expect(find.text('গ্রুপ ছাড়ুন'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await _settle(tester);
    await _tap(tester, find.text('ভাইয়া'));
    expect(find.text('রিপোর্ট করুন'), findsNothing);
  });

  testWidgets('a link to someone else\'s group', (tester) async {
    await _open(tester, RoutePaths.group('fam'), uid: null, docs: _family());
    await _expectText(tester, 'এই গ্রুপটি আপনার জন্য আর খোলা নেই।');
    expect(find.text('তালিকা থেকে সরান'), findsNothing);
  });

  // Overflows fail the test by themselves.
  for (final (name, size, scale, language) in [
    ('iPhone SE at 200% text', const Size(375, 667), 2.0, 'bn'),
    ('small Android, English', const Size(360, 640), 1.0, 'en'),
    ('tablet', const Size(834, 1112), 1.0, 'bn'),
  ]) {
    testWidgets('every screen fits: $name', (tester) async {
      final semantics = tester.ensureSemantics();
      await _open(
        tester,
        RoutePaths.groups,
        docs: _family(owner: 'me', splitMode: 'even'),
        size: size,
        textScale: scale,
        language: language,
      );
      final router = ProviderScope.containerOf(
        tester.element(find.byType(_App)),
      ).read(appRouterProvider);
      for (final route in [
        RoutePaths.group('fam'),
        RoutePaths.groupSettings('fam'),
        RoutePaths.groupNew,
        RoutePaths.groupJoin,
      ]) {
        router.go(route);
        await _settle(tester);
        final list = find.byType(Scrollable).first;
        for (var i = 0; i < 6; i++) {
          await tester.drag(list, const Offset(0, -400));
          await tester.pump(const Duration(milliseconds: 100));
        }
      }
      router.go(RoutePaths.group('fam'));
      await _settle(tester);
      await _tap(tester, find.byIcon(Icons.more_horiz_rounded));
      await tester.tapAt(const Offset(10, 10));
      await _settle(tester);
      await _tap(tester, find.text('আপু'));
      final report = language == 'bn' ? 'রিপোর্ট' : 'Report';
      await _tap(tester, find.textContaining(report));
      await _tap(tester, find.byType(ChoiceRow).last);
      await _tap(tester, find.byType(AppButton).last);
      expect(find.byType(ChoiceRow), findsNothing);
      semantics.dispose();
    });
  }
}
