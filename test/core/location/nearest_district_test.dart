import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/location/geo_point.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';

void main() {
  late List<District> districts;
  setUpAll(() async => districts = await loadBundledDistricts());

  test('distance Dhaka to Chattogram is about 215 km', () {
    final dhaka = districts.byId('dhaka')!;
    final ctg = districts.byId('chattogram')!;
    expect(
      distanceKm(
        GeoPoint(dhaka.latitude, dhaka.longitude),
        GeoPoint(ctg.latitude, ctg.longitude),
      ),
      closeTo(215, 10),
    );
  });

  test('a point in a city maps to that district', () {
    expect(districts.nearestTo(const GeoPoint(23.78, 90.40))?.id, 'dhaka');
    expect(districts.nearestTo(const GeoPoint(24.90, 91.87))?.id, 'sylhet');
    expect(districts.nearestTo(const GeoPoint(22.82, 89.55))?.id, 'khulna');
  });

  test('the country edges still find a district', () {
    // Teknaf, the southern tip.
    expect(districts.nearestTo(const GeoPoint(20.86, 92.30))?.id, 'coxs-bazar');
    // Tetulia, the northern tip.
    expect(districts.nearestTo(const GeoPoint(26.48, 88.35))?.id, 'panchagarh');
  });

  test('far outside Bangladesh finds nothing', () {
    expect(districts.nearestTo(const GeoPoint(51.51, -0.13)), isNull); // London
    expect(districts.nearestTo(const GeoPoint(28.61, 77.21)), isNull); // Delhi
    expect(districts.nearestTo(const GeoPoint(21.42, 39.83)), isNull); // Makkah
    expect(<District>[].nearestTo(const GeoPoint(23.78, 90.40)), isNull);
  });
}
