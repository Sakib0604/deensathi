import 'dart:convert';

import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/location/district.dart';
import 'package:deensathi/core/location/district_repository.dart';

/// Reads `assets/data/districts.json`. [loadJson] is injected so tests can
/// pass a string instead of the asset bundle.
class AssetDistrictRepository implements DistrictRepository {
  const AssetDistrictRepository({required this.loadJson});

  static const String assetPath = 'assets/data/districts.json';

  final Future<String> Function() loadJson;

  @override
  Future<Result<List<District>>> allDistricts() async {
    try {
      final doc = jsonDecode(await loadJson()) as Map<String, dynamic>;
      final rows = (doc['districts'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      return Ok(rows.map(_fromJson).toList(growable: false));
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'District data: $e'));
    }
  }

  static District _fromJson(Map<String, dynamic> json) => District(
    id: json['id'] as String,
    nameEn: json['nameEn'] as String,
    nameBn: json['nameBn'] as String,
    division: json['division'] as String,
    latitude: (json['lat'] as num).toDouble(),
    longitude: (json['lon'] as num).toDouble(),
  );
}
