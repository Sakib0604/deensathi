import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/features/admin/domain/entities/push_request.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/push_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/admin_panel.dart';

const _queue = 'admin/pushQueue';

Map<String, Object?> _doc(String state, {String? problem}) => {
  'texts': {
    'en': {'title': 'Hello', 'body': 'World'},
  },
  'route': '/duas',
  'state': state,
  'byUid': 'mod',
  'at': DateTime(2027),
  'problem': ?problem,
};

void main() {
  testWidgets('messages are for the owner only', (tester) async {
    await pumpAdmin(tester, staffMember(StaffRole.moderator));
    expect(find.text(AdminText.messages), findsNothing);
  });

  testWidgets('the owner writes, reads it again, queues and withdraws', (
    tester,
  ) async {
    final (store, _) = await pumpAdmin(
      tester,
      staffMember(StaffRole.owner),
      size: const Size(1280, 2400),
    );
    await tapText(tester, AdminText.messages);
    // Both languages are needed for everyone: this does nothing yet.
    await tester.enterText(find.byType(TextField).at(0), ' শিরোনাম ');
    await tester.enterText(find.byType(TextField).at(1), 'লেখা');
    await tapText(tester, PushPageText.queue);
    expect(find.text(PushPageText.queueTitle), findsNothing);

    await tester.enterText(find.byType(TextField).at(2), 'x' * 101);
    await tester.enterText(find.byType(TextField).at(3), 'Body');
    await tester.pumpAndSettle();
    expect(find.text(PushPageText.tooLong(PushText.maxTitle)), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(2), 'Title');
    await tapText(tester, PushPageText.screen(PushScreen.timetable));
    await tapText(tester, PushPageText.queue);
    expect(find.textContaining('Bangla: শিরোনাম\nলেখা'), findsOneWidget);
    expect(store.commits, 0);

    store.nextFailure = const AppFailure(FailureType.forbidden);
    await tapText(tester, PushPageText.queue);
    expect(find.text(AdminText.failed), findsOneWidget);
    expect(find.text('Title'), findsOneWidget); // still here to retry

    await tapText(tester, PushPageText.queue);
    await tapText(tester, PushPageText.queue);
    final request = store.docs[_queue]!;
    expect(request['state'], 'queued');
    expect(request['route'], '/timetable');
    expect(request['texts'], {
      'bn': {'title': 'শিরোনাম', 'body': 'লেখা'},
      'en': {'title': 'Title', 'body': 'Body'},
    });
    expect(find.byType(TextField), findsNothing); // one at a time

    await tapText(tester, PushPageText.withdraw);
    expect(store.docs[_queue]!['state'], 'withdrawn');
    expect(find.byType(TextField), findsNWidgets(4));
  });

  testWidgets('one language, on a phone; typed text survives switching', (
    tester,
  ) async {
    final (store, _) = await pumpAdmin(
      tester,
      staffMember(StaffRole.owner),
      size: const Size(375, 1800),
    );
    await tester.tap(find.byIcon(Icons.campaign_outlined));
    await tester.pumpAndSettle();
    await tapText(tester, PushPageText.only(PushLanguage.en));
    await tester.enterText(find.byType(TextField).at(0), 'Title');
    await tester.enterText(find.byType(TextField).at(1), 'Body');
    await tapText(tester, PushPageText.only(PushLanguage.bn));
    expect(find.text('Title'), findsNothing);
    await tapText(tester, PushPageText.only(PushLanguage.en));
    expect(find.text('Title'), findsOneWidget);
    await tapText(tester, PushPageText.queue);
    await tapText(tester, PushPageText.queue);
    expect((store.docs[_queue]!['texts']! as Map).keys, ['en']);
    expect(store.docs[_queue]!['route'], '');
    expect(tester.takeException(), isNull);
  });

  testWidgets('says how the last one went', (tester) async {
    final (store, _) = await pumpAdmin(
      tester,
      staffMember(StaffRole.owner),
      docs: {_queue: _doc('failed', problem: 'Because.')},
    );
    await tapText(tester, AdminText.messages);
    expect(find.text('Because.'), findsOneWidget);
    expect(find.byType(TextField), findsWidgets);

    store.docs[_queue] = _doc('sending');
    await tester.tap(find.byIcon(Icons.refresh_rounded));
    await tester.pumpAndSettle();
    expect(find.text(PushPageText.sendingBody), findsOneWidget);
    expect(find.text(PushPageText.withdraw), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });
}
