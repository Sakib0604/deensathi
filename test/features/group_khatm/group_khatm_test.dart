import 'dart:io';
import 'dart:math';

import 'package:deensathi/features/group_khatm/domain/entities/group_input.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';
import 'package:deensathi/features/group_khatm/domain/entities/group_limits.dart';
import 'package:flutter_test/flutter_test.dart';

GroupKhatm _group({
  List<String> members = const ['owner', 'b', 'c'],
  Map<int, JuzClaim> juz = const {},
  GroupStatus status = GroupStatus.active,
  int maxMembers = 30,
}) => GroupKhatm(
  id: 'g',
  name: 'Family',
  ownerUid: 'owner',
  splitMode: SplitMode.choose,
  deadline: DateTime(2027, 3, 11),
  maxMembers: maxMembers,
  status: status,
  round: 1,
  inviteCode: 'x' * GroupLimits.inviteCodeLength,
  members: {
    // Listed in reverse, so order must come from the join time.
    for (final (i, uid) in members.indexed.toList().reversed)
      uid: GroupMember(uid: uid, name: uid, joinedAt: DateTime(2027, 1, 1 + i)),
  },
  juz: juz,
);

JuzClaim _claimed(String uid) => JuzClaim(uid: uid, status: JuzStatus.claimed);
JuzClaim _done(String uid) => JuzClaim(uid: uid, status: JuzStatus.done);

void main() {
  test('a juz is free until taken, and again if its taker leaves unread', () {
    final g = _group(
      juz: {1: _claimed('b'), 2: _claimed('gone'), 3: _done('gone')},
    );
    expect([g.isFree(1), g.isFree(2), g.isFree(3)], [false, true, false]);
    expect(g.freeJuz.length, 28);
    expect(g.doneCount, 1);
    expect(g.juzOf('b'), [1]);
  });

  test('who may claim, release, finish and undo', () {
    final g = _group(juz: {1: _claimed('b'), 2: _done('b')});
    expect(g.canClaim(3, 'c'), isTrue);
    expect(g.canClaim(1, 'c'), isFalse);
    expect(g.canClaim(3, 'stranger'), isFalse);
    expect([g.canClaim(0, 'c'), g.canClaim(31, 'c')], [false, false]);
    expect(
      [
        for (final u in ['b', 'c', 'owner']) g.canRelease(1, u),
      ],
      [true, false, true],
    );
    expect(g.canRelease(2, 'owner'), isFalse, reason: 'already read');
    expect([g.canMarkDone(1, 'b'), g.canMarkDone(1, 'owner')], [true, false]);
    expect([g.canUndoDone(2, 'b'), g.canUndoDone(2, 'owner')], [true, false]);
  });

  test('nothing changes once completed or archived', () {
    for (final status in [GroupStatus.completed, GroupStatus.archived]) {
      final g = _group(juz: {1: _claimed('b'), 2: _done('b')}, status: status);
      expect(g.canClaim(3, 'b'), isFalse);
      expect(g.canRelease(1, 'b'), isFalse);
      expect(g.canMarkDone(1, 'b'), isFalse);
      expect(g.canUndoDone(2, 'b'), isFalse);
    }
  });

  test('the longest-standing other member succeeds the owner', () {
    expect(_group().successor?.uid, 'b');
    expect(_group(members: ['owner']).successor, isNull);
  });

  test('full, and the lowest limit the owner may set', () {
    expect(_group(maxMembers: 3).isFull, isTrue);
    expect(_group().lowestMaxMembers, 3);
    expect(_group(members: ['owner']).lowestMaxMembers, 2);
  });

  group('evenSplit', () {
    test('neighbouring juz in join order, sizes differ by at most one', () {
      final split = _group(members: ['owner', 'b', 'c', 'd']).evenSplit();
      expect(split.length, 30);
      List<int> of(String uid) => [
        for (final e in split.entries)
          if (e.value == uid) e.key,
      ];
      expect(of('owner'), [1, 2, 3, 4, 5, 6, 7, 8]);
      expect(of('b'), [9, 10, 11, 12, 13, 14, 15, 16]);
      expect([of('c').length, of('d').length], [7, 7]);
    });

    test('juz already read stay and count towards the share', () {
      final split = _group(
        juz: {for (var n = 1; n <= 6; n++) n: _done('b'), 7: _claimed('c')},
      ).evenSplit();
      expect(split.keys, [for (var n = 7; n <= 30; n++) n]);
      int count(String uid) => split.values.where((u) => u == uid).length;
      expect([count('owner'), count('b') + 6, count('c')], [10, 10, 10]);
    });

    test('every size from 1 to 30 members covers all 30 juz', () {
      for (var m = 1; m <= 30; m++) {
        final members = ['owner', for (var i = 1; i < m; i++) 'm$i'];
        final split = _group(members: members).evenSplit();
        expect(split.length, 30, reason: '$m members');
        expect(split.values.toSet().length, m);
      }
    });
  });

  group('GroupInput', () {
    test('names are tidied; empty or too long is refused', () {
      expect(GroupInput.groupName('  আমাদের \n পরিবার '), 'আমাদের পরিবার');
      expect(GroupInput.groupName('   '), isNull);
      expect(
        GroupInput.displayName('a' * GroupLimits.maxDisplayName),
        isNotNull,
      );
      expect(
        GroupInput.displayName('a' * (GroupLimits.maxDisplayName + 1)),
        isNull,
      );
    });

    test('invite codes are 128-bit, link-safe and different', () {
      final codes = {for (var i = 0; i < 200; i++) GroupInput.newInviteCode()};
      expect(codes.length, 200);
      expect(codes.every(GroupInput.isInviteCode), isTrue);
      final code = 'aB3_-' * 4 + 'xy';
      const base = 'https://deen-sathi-35833.web.app';
      for (final text in [
        ' $code ',
        '$base/join/$code',
        'Join us: $base/join/$code?x=1 today',
      ]) {
        expect(GroupInput.inviteCodeIn(text), code, reason: text);
      }
      for (final text in ['', '$base/join/', '$base/join/${code}9', '$code!']) {
        expect(GroupInput.inviteCodeIn(text), isNull, reason: text);
      }
      expect(GroupInput.isInviteCode('short'), isFalse);
      expect(GroupInput.isInviteCode('${'a' * 21}/'), isFalse);
      expect(
        GroupInput.newInviteCode(Random(1)),
        GroupInput.newInviteCode(Random(1)),
      );
    });

    test('deadlines run to the end of the last day', () {
      final now = DateTime(2027, 1, 13, 15);
      final last = DateTime(2027, 3, 10);
      DateTime? end(GroupDeadline d, [DateTime? at]) =>
          d.endsAt(now: at ?? now, ramadanLastDay: last);
      expect(end(GroupDeadline.tenDays), DateTime(2027, 1, 24));
      expect(end(GroupDeadline.twentyDays), DateTime(2027, 2, 3));
      expect(end(GroupDeadline.withinRamadan), DateTime(2027, 3, 11));
      expect(end(GroupDeadline.withinRamadan, DateTime(2027, 3, 12)), isNull);
      expect(end(GroupDeadline.withinRamadan, DateTime(2026, 9)), isNull);
    });
  });

  test('firestore.rules enforces the same limits', () {
    final rules = File('firebase/firestore.rules').readAsStringSync();
    for (final (name, value) in [
      ('maxGroupsPerUser', GroupLimits.maxGroupsPerUser),
      ('maxOwnedGroups', GroupLimits.maxOwnedGroups),
      ('maxMembersLimit', GroupLimits.maxMembers),
      ('minMembersLimit', GroupLimits.minMembers),
      ('maxGroupName', GroupLimits.maxGroupName),
      ('maxDisplayName', GroupLimits.maxDisplayName),
      ('maxDeadlineDays', GroupLimits.maxDeadlineDays),
    ]) {
      expect(rules, contains('function $name() { return $value; }'));
    }
    expect(rules, contains('{${GroupLimits.inviteCodeLength}}'));
  });

  test('days left count calendar days, the deadline ends the last one', () {
    GroupKhatm until(DateTime deadline) => GroupKhatm(
      id: 'g',
      name: 'G',
      ownerUid: 'a',
      splitMode: SplitMode.even,
      deadline: deadline,
      maxMembers: 5,
      status: GroupStatus.active,
      round: 1,
      inviteCode: '',
      members: {'a': GroupMember(uid: 'a', name: 'A', joinedAt: deadline)},
      juz: const {
        1: JuzClaim(uid: 'a', status: JuzStatus.done),
        2: JuzClaim(uid: 'a', status: JuzStatus.claimed),
        3: JuzClaim(uid: 'gone', status: JuzStatus.claimed),
      },
    );
    final now = DateTime(2027, 2, 9, 23, 30);
    final end = GroupDeadline.tenDays.endsAt(
      now: now,
      ramadanLastDay: DateTime(2027, 3, 10),
    )!;
    final group = until(end);
    expect(group.lastDay, DateTime(2027, 2, 19));
    expect(group.daysLeft(now), 10);
    expect(group.daysLeft(DateTime(2027, 2, 19, 23)), 0);
    expect(group.daysLeft(DateTime(2027, 2, 20)), -1);
    // The server's time arrives in UTC.
    expect(until(end.toUtc()).lastDay, DateTime(2027, 2, 19));

    expect(
      [for (var n = 1; n <= 4; n++) group.viewOf(n, 'a')],
      [JuzView.done, JuzView.mine, JuzView.free, JuzView.free],
    );
    expect(group.viewOf(2, 'b'), JuzView.taken);
    expect(group.unreadOf('a'), [2]);
    expect([group.awaitsSplit('a'), group.awaitsSplit('b')], [true, false]);
  });
}
