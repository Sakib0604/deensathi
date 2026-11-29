import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Platform interface for the device compass. The rest of the app uses
/// this, never a plugin, so tests can fake it.
abstract interface class CompassService {
  /// Headings in degrees from north (clockwise), or null when this device
  /// (or platform, such as the web) has no compass.
  Stream<double>? headings();
}

/// Used until a compass plugin is added, and on the web: the Qibla screen
/// then shows the bearing with north at the top.
class NoCompassService implements CompassService {
  const NoCompassService();

  @override
  Stream<double>? headings() => null;
}

final compassServiceProvider = Provider<CompassService>(
  (ref) => const NoCompassService(),
);
