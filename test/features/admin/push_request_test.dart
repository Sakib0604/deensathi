import 'dart:convert';
import 'dart:io';

import 'package:deensathi/app/router/app_router.dart';
import 'package:deensathi/app/router/push_opener.dart';
import 'package:deensathi/core/push/push_topics.dart';
import 'package:deensathi/features/admin/domain/entities/push_request.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  test(
    'firebase/push_screens.json, which the job reads, has the same list',
    () {
      expect(
        jsonDecode(File('firebase/push_screens.json').readAsStringSync()),
        [for (final s in PushScreen.values) s.route],
      );
    },
  );

  test('the app opens every one of them', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final container = ProviderContainer(
      overrides: await fixedDayOverrides(DateTime(2027, 1, 20)),
    );
    addTearDown(container.dispose);
    final router = container.read(appRouterProvider);
    for (final s in PushScreen.values) {
      expect(pushDestination(router, s.route), s.route);
    }
  });

  test('phones are on the topics the job sends to', () {
    expect(
      PushTopics.all,
      containsAll([for (final l in PushLanguage.values) l.topic]),
    );
  });

  test('a message is ready with every text filled in and short enough', () {
    PushMessageDraft draft(String title, String body) => PushMessageDraft(
      texts: {PushLanguage.en: PushText(title: title, body: body)},
    );
    expect(draft('T', 'B').isReady, isTrue);
    expect(draft('x' * 100, 'x' * 400).isReady, isTrue);
    expect(draft(' ', 'B').isReady, isFalse);
    expect(draft('T', '').isReady, isFalse);
    expect(draft('x' * 101, 'B').isReady, isFalse);
    expect(draft('T', 'x' * 401).isReady, isFalse);
    expect(const PushMessageDraft(texts: {}).isReady, isFalse);
  });
}
