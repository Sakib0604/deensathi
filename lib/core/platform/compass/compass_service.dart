import 'package:deensathi/core/platform/compass/compass_service_stub.dart'
    if (dart.library.io) 'package:deensathi/core/platform/compass/compass_service_mobile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Platform interface for the device compass. The rest of the app uses
/// this, never a plugin, so tests can fake it.
abstract interface class CompassService {
  /// Headings in degrees from magnetic north (clockwise). Emits a single
  /// null when this device (or platform, such as the web) has no compass.
  Stream<double?> headings();
}

/// The web, and devices without a magnetometer: the Qibla screen shows the
/// bearing with north at the top.
class NoCompassService implements CompassService {
  const NoCompassService();

  @override
  Stream<double?> headings() => Stream.value(null);
}

/// Mobile: flutter_qiblah (behind a conditional import, because it uses
/// `dart:io`). Web: [NoCompassService].
final compassServiceProvider = Provider<CompassService>(
  (ref) => createCompassService(),
);
