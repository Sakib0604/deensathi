import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/location/asset_district_repository.dart';
import 'package:deensathi/core/location/district.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  group('bundled district data', () {
    late List<District> districts;
    setUpAll(() async => districts = await loadBundledDistricts());

    test('has all 64 districts with unique slug ids', () {
      expect(districts, hasLength(64));
      expect(districts.map((d) => d.id).toSet(), hasLength(64));
      for (final d in districts) {
        expect(d.id, matches(RegExp(r'^[a-z]+(-[a-z]+)*$')), reason: d.id);
      }
    });

    test('every district has both names and 8 divisions are covered', () {
      for (final d in districts) {
        expect(d.nameEn, isNotEmpty);
        expect(d.nameBn, isNotEmpty);
      }
      expect(districts.map((d) => d.division).toSet(), hasLength(8));
    });

    test('every coordinate lies inside Bangladesh', () {
      for (final d in districts) {
        expect(d.latitude, inInclusiveRange(20.5, 26.7), reason: d.id);
        expect(d.longitude, inInclusiveRange(88.0, 92.7), reason: d.id);
      }
    });

    test('includes the default district', () {
      expect(districts.byId('dhaka')?.nameBn, 'ঢাকা');
    });
  });

  group('search', () {
    late List<District> districts;
    setUpAll(() async => districts = await loadBundledDistricts());

    test('matches Bangla and English names, ignoring case', () {
      expect(districts.search('সিলেট', bangla: true).single.id, 'sylhet');
      expect(districts.search('SYL', bangla: false).single.id, 'sylhet');
      expect(districts.search('  ', bangla: true), hasLength(64));
      expect(districts.search('xyz', bangla: true), isEmpty);
    });

    test('sorts by the name in the current language', () {
      final english = districts.search('', bangla: false);
      expect(english.first.nameEn, 'Bagerhat');
      expect(english.last.nameEn, 'Thakurgaon');
    });

    test('byId returns null for missing or unknown ids', () {
      expect(districts.byId(null), isNull);
      expect(districts.byId('atlantis'), isNull);
    });
  });

  test('repository returns an error for unreadable data', () async {
    final result = await AssetDistrictRepository(
      loadJson: () async => '{"districts": "oops"}',
    ).allDistricts();
    expect(result, isA<Err<List<District>>>());
  });
}
