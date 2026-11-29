import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/settings/settings_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// All districts, loaded once in `bootstrap()` (a small bundled file) so the
/// rest of the app can read them synchronously.
final districtsProvider = Provider<List<District>>(
  (ref) => throw UnimplementedError('districtsProvider is set in bootstrap()'),
);

/// District used before the user picks one (and if a saved id is unknown).
const String defaultDistrictId = 'dhaka';

/// The user's district, falling back to Dhaka; null only if the bundled list
/// failed to load.
final selectedDistrictProvider = Provider<District?>((ref) {
  final districts = ref.watch(districtsProvider);
  final chosen = ref.watch(appSettingsProvider.select((s) => s.districtId));
  return districts.byId(chosen) ?? districts.byId(defaultDistrictId);
});
