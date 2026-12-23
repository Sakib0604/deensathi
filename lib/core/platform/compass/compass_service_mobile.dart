import 'package:deensathi/core/platform/compass/compass_service.dart';
import 'package:flutter_compass_v2/flutter_compass_v2.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';

CompassService createCompassService() => const QiblahCompassService();

/// Heading only: the Qibla bearing itself comes from the chosen district,
/// so the compass never needs GPS. (Magnetic declination in Bangladesh is
/// under 1°, inside the facing tolerance.)
class QiblahCompassService implements CompassService {
  const QiblahCompassService();

  @override
  Stream<double?> headings() async* {
    final bool supported;
    try {
      supported = await FlutterQiblah.androidDeviceSensorSupport() ?? false;
    } on Object {
      yield null;
      return;
    }
    final events = FlutterCompass.events;
    if (!supported || events == null) {
      yield null;
      return;
    }
    yield* events
        .map((e) => e.heading)
        .where((h) => h != null)
        .map((h) => (h! % 360 + 360) % 360);
  }
}
