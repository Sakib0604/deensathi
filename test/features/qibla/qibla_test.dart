import 'package:deensathi/core/location/geo_point.dart';
import 'package:deensathi/core/platform/compass/compass_service.dart';
import 'package:deensathi/features/qibla/domain/qibla.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bearings match well-known Qibla directions', () {
    // Published values: London ≈ 119.0°, New York ≈ 58.5°, Dhaka ≈ 277.6°.
    expect(
      Qibla.from(const GeoPoint(51.5074, -0.1278)).bearing,
      closeTo(119.0, 0.3),
    );
    expect(
      Qibla.from(const GeoPoint(40.7128, -74.0060)).bearing,
      closeTo(58.5, 0.3),
    );
    final dhaka = Qibla.from(const GeoPoint(23.8103, 90.4125));
    expect(dhaka.bearing, closeTo(277.6, 0.3));
    expect(dhaka.point, CompassPoint.west);
    expect(dhaka.distanceKm, closeTo(5250, 100));
  });

  test('compass points split the circle evenly', () {
    expect(CompassPoint.of(0), CompassPoint.north);
    expect(CompassPoint.of(359), CompassPoint.north);
    expect(CompassPoint.of(22.4), CompassPoint.north);
    expect(CompassPoint.of(22.6), CompassPoint.northEast);
    expect(CompassPoint.of(-90), CompassPoint.west);
    expect(CompassPoint.of(292.6), CompassPoint.northWest);
  });

  test('turning: relative angle and facing tolerance', () {
    const q = Qibla(bearing: 277, distanceKm: 0);
    expect(q.relativeTo(277), 0);
    expect(q.relativeTo(200), 77, reason: 'Qibla is to the right');
    expect(q.relativeTo(300), -23, reason: 'to the left');
    expect(q.relativeTo(10), -93, reason: 'across north');
    expect(q.isFacing(273), isTrue);
    expect(q.isFacing(270), isFalse);
  });

  test('no compass reports a single null heading', () async {
    expect(await const NoCompassService().headings().toList(), [null]);
  });
}
