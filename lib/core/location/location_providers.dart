import 'package:deensathi/core/location/district.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// All districts, loaded once in `bootstrap()` (a small bundled file) so the
/// rest of the app can read them synchronously.
final districtsProvider = Provider<List<District>>(
  (ref) => throw UnimplementedError('districtsProvider is set in bootstrap()'),
);
