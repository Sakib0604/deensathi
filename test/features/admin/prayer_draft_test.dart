import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/features/admin/domain/entities/prayer_draft.dart';
import 'package:deensathi/features/admin/domain/entities/prayer_preview.dart';
import 'package:deensathi/features/admin/domain/entities/staff.dart';
import 'package:deensathi/features/prayer_times/domain/entities/prayer_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('minutes stay within the limit; zero is no offset', () {
    var v = const PrayerValues().set('dhaka', Prayer.fajr, 9);
    expect(v.of('dhaka', Prayer.fajr), 5);
    v = v.set('dhaka', Prayer.fajr, -9);
    expect(v.of('dhaka', Prayer.fajr), -5);
    v = v.set('dhaka', Prayer.fajr, 0);
    expect(v.offsets, isEmpty);
    expect(v.isSameAs(const PrayerValues()), isTrue);
  });

  test('odd stored values are left out; the rest survives the round trip', () {
    final read = PrayerValues.fromJson(const {
      'offsets': {
        'dhaka': {'fajr': -1, 'lunch': 2, 'asr': 6, 'isha': 1.5},
        'bogura': 'x',
        'khulna': {'asr': 0},
      },
      'ramadanStart': '2027-02-09',
    });
    expect(read.offsets, {
      'dhaka': {Prayer.fajr: -1},
    });
    expect(read.ramadanStart, DateTime(2027, 2, 9));
    expect(PrayerValues.fromJson(read.toJson()).isSameAs(read), isTrue);
    expect(PrayerValues.fromJson(null).isSameAs(const PrayerValues()), isTrue);
  });

  test('the app accepts exactly what is published', () {
    final json =
        const PrayerValues()
                .set('dhaka', Prayer.maghrib, 2)
                .toJson()['offsets']!
            as Map<String, Object?>;
    expect(
      (json['dhaka']! as Map).keys,
      everyElement(isIn(AppFlags.prayerNames)),
    );
    expect({for (final p in Prayer.values) p.name}, AppFlags.prayerNames);
  });

  test('a change says district, prayer, from and to', () {
    final live = const PrayerValues().set('dhaka', Prayer.fajr, 1);
    final next = live
        .set('dhaka', Prayer.fajr, 0)
        .set('bogura', Prayer.isha, 2);
    final changes = live.changesTo(next);
    expect(changes.keys, unorderedEquals(['dhaka', 'bogura']));
    final fajr = changes['dhaka']!.single;
    expect((fajr.prayer, fajr.from, fajr.to), (Prayer.fajr, 1, 0));
    expect(live.isSameAs(live.withRamadanStart(DateTime(2027, 2, 8))), isFalse);
  });

  test('Ramadan 2027 can be announced for 7, 8 or 9 February', () {
    expect(PrayerValues.ramadanChoices(DateTime(2026, 12, 30)), [
      DateTime(2027, 2, 7),
      DateTime(2027, 2, 8),
      DateTime(2027, 2, 9),
    ]);
  });

  test('nobody reviews their own draft', () {
    PrayerDraft draft(DraftState state) => PrayerDraft(
      id: 'd',
      values: const PrayerValues(),
      state: state,
      byUid: 'boss',
      at: DateTime(2027),
    );
    Staff who(String uid, StaffRole role) =>
        Staff(uid: uid, label: uid, role: role);
    final waiting = draft(DraftState.draft);
    expect(waiting.canBeReviewedBy(who('boss', StaffRole.owner)), isFalse);
    expect(waiting.canBeReviewedBy(who('two', StaffRole.owner)), isTrue);
    expect(waiting.canBeReviewedBy(who('rev', StaffRole.reviewer)), isTrue);
    expect(waiting.canBeReviewedBy(who('mod', StaffRole.moderator)), isFalse);
    expect(
      draft(DraftState.approved).canBeReviewedBy(who('two', StaffRole.owner)),
      isFalse,
    );
  });

  test('a preview shows Bangladesh time and adds the offset', () {
    final fajr = DateTime.utc(2027, 2, 8, 23, 14);
    final preview = PrayerPreview.of(
      PrayerSchedule(
        date: DateTime(2027, 2, 9),
        times: {Prayer.fajr: fajr.toLocal()},
        sehriEnd: fajr,
        iftar: fajr,
      ),
    );
    expect(preview.at(Prayer.fajr), DateTime.utc(2027, 2, 9, 5, 14));
    expect(preview.at(Prayer.fajr, -2), DateTime.utc(2027, 2, 9, 5, 12));
  });
}
