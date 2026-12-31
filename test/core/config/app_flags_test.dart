import 'dart:convert';
import 'package:deensathi/core/config/app_flags.dart';
import 'package:flutter_test/flutter_test.dart';

AppFlags _flags(Map<String, String> raw) =>
    AppFlags.fromValues({...AppFlags.defaultValues, ...raw});

void main() {
  test('built-in defaults: tools on, online features off', () {
    final flags = _flags({});
    expect(flags.khatmPlanner && flags.tracker && flags.qibla, isTrue);
    expect(
      flags.groupKhatm || flags.trackerSync || flags.googleSignIn,
      isFalse,
    );
    expect(flags.reportButton, isFalse);
    expect(flags.hijriOffsetBd, -1);
    expect(flags.ramadanStartBd, isNull);
    expect(flags.districtOffsets, isEmpty);
    expect(flags.announcement, isNull);
  });

  test('defaultValues and the default constructor agree', () {
    final fromValues = AppFlags.fromValues(AppFlags.defaultValues);
    const plain = AppFlags();
    expect(fromValues.hijriOffsetBd, plain.hijriOffsetBd);
    expect(fromValues.getAndroidAppBanner, plain.getAndroidAppBanner);
    expect(fromValues.widget, plain.widget);
  });

  test('switches read true/false and ignore anything else', () {
    expect(_flags({FlagKeys.qibla: 'false'}).qibla, isFalse);
    expect(_flags({FlagKeys.qibla: 'nope'}).qibla, isTrue);
    expect(_flags({FlagKeys.groupKhatm: 'true'}).groupKhatm, isTrue);
  });

  test('report button is forced on while Group Khatm is on', () {
    final flags = _flags({
      FlagKeys.groupKhatm: 'true',
      FlagKeys.reportButton: 'false',
    });
    expect(flags.reportButton, isTrue);
  });

  test('emergency switch turns every online feature off', () {
    final flags = _flags({
      FlagKeys.groupKhatm: 'true',
      FlagKeys.trackerSync: 'true',
      FlagKeys.googleSignIn: 'true',
      FlagKeys.reportButton: 'true',
      FlagKeys.emergencyOnlineOff: 'true',
    });
    expect([
      flags.groupKhatm,
      flags.trackerSync,
      flags.googleSignIn,
      flags.reportButton,
    ], everyElement(isFalse));
    expect(flags.duas, isTrue, reason: 'offline tools stay on');
  });

  test('Hijri offset accepts -3..3 only', () {
    expect(_flags({FlagKeys.hijriOffsetBd: '0'}).hijriOffsetBd, 0);
    expect(_flags({FlagKeys.hijriOffsetBd: '-2'}).hijriOffsetBd, -2);
    expect(_flags({FlagKeys.hijriOffsetBd: '7'}).hijriOffsetBd, -1);
    expect(_flags({FlagKeys.hijriOffsetBd: 'x'}).hijriOffsetBd, -1);
  });

  test('Ramadan start must be a real YYYY-MM-DD date', () {
    expect(
      _flags({FlagKeys.ramadanStartBd: '2027-02-08'}).ramadanStartBd,
      DateTime(2027, 2, 8),
    );
    expect(
      _flags({FlagKeys.ramadanStartBd: '2027-02-31'}).ramadanStartBd,
      isNull,
    );
    expect(_flags({FlagKeys.ramadanStartBd: '8 Feb'}).ramadanStartBd, isNull);
  });

  test('announcement needs Bangla text; English falls back to it', () {
    expect(
      _flags({
        FlagKeys.announcementBanner: '{"bn":"ঈদ মোবারক","en":"Eid Mubarak"}',
      }).announcement?.en,
      'Eid Mubarak',
    );
    expect(
      _flags({
        FlagKeys.announcementBanner: '{"bn":"ঈদ মোবারক","en":""}',
      }).announcement?.en,
      'ঈদ মোবারক',
    );
    expect(
      _flags({FlagKeys.announcementBanner: '{"en":"Eid"}'}).announcement,
      isNull,
    );
    expect(
      _flags({FlagKeys.announcementBanner: 'not json'}).announcement,
      isNull,
    );
  });

  test('an announcement ends after its last day', () {
    Announcement? until(Object? day) => _flags({
      FlagKeys.announcementBanner: jsonEncode({
        'bn': 'ক',
        'en': '',
        'until': day,
      }),
    }).announcement;
    final a = until('2027-01-03')!;
    expect(a.isShownOn(DateTime(2027, 1, 3)), isTrue);
    expect(a.isShownOn(DateTime(2027, 1, 4)), isFalse);
    expect(until('')!.isShownOn(DateTime(2030)), isTrue);
    for (final odd in ['2027-02-31', 'soon', 5]) {
      expect(until(odd), isNull, reason: '$odd');
    }
    expect(_flags({FlagKeys.announcementBanner: '{}'}).announcement, isNull);
  });

  group('district offsets', () {
    test('valid entries are kept', () {
      final flags = _flags({
        FlagKeys.districtOffsets:
            '{"dhaka":{"fajr":-1,"maghrib":2},"sylhet":{}}',
      });
      expect(flags.offsetsFor('dhaka'), {'fajr': -1, 'maghrib': 2});
      expect(flags.offsetsFor('sylhet'), isEmpty);
      expect(flags.offsetsFor('khulna'), isEmpty);
    });

    test('a district with any bad value is dropped entirely', () {
      final flags = _flags({
        FlagKeys.districtOffsets:
            '{"dhaka":{"fajr":-1,"maghrib":9},"khulna":{"lunch":1},'
            '"rajshahi":{"fajr":"2"},"sylhet":{"isha":5}}',
      });
      expect(flags.districtOffsets.keys, ['sylhet']);
    });

    test('broken JSON means no offsets, not a crash', () {
      expect(
        _flags({FlagKeys.districtOffsets: '{oops'}).districtOffsets,
        isEmpty,
      );
      expect(
        _flags({FlagKeys.districtOffsets: '[1,2]'}).districtOffsets,
        isEmpty,
      );
    });
  });
}
