import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/location/district.dart';

abstract interface class DistrictRepository {
  /// All 64 districts, bundled with the app (no network).
  Future<Result<List<District>>> allDistricts();
}
