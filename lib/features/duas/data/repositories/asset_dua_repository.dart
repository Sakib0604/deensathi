import 'dart:convert';

import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/duas/domain/entities/dua.dart';
import 'package:deensathi/features/duas/domain/repositories/dua_repository.dart';

/// Reads `assets/data/duas.json`. [loadJson] is injected so tests can read
/// the file from disk.
class AssetDuaRepository implements DuaRepository {
  const AssetDuaRepository({required this.loadJson});

  static const String assetPath = 'assets/data/duas.json';

  final Future<String> Function() loadJson;

  @override
  Future<Result<List<Dua>>> allDuas() async {
    try {
      final doc = jsonDecode(await loadJson()) as Map<String, dynamic>;
      final rows = (doc['duas'] as List<dynamic>).cast<Map<String, dynamic>>();
      return Ok(rows.map(_fromJson).toList(growable: false));
    } on Object catch (e) {
      return Err(AppFailure(FailureType.unknown, message: 'Dua data: $e'));
    }
  }

  static Dua _fromJson(Map<String, dynamic> json) {
    final category = DuaCategory.fromId(json['category'] as String);
    if (category == null) {
      throw FormatException('Unknown dua category in ${json['id']}');
    }
    final when = json['when'] as Map<String, dynamic>?;
    return Dua(
      id: json['id'] as String,
      category: category,
      title: _text(json['title']),
      when: when == null ? null : _text(when),
      arabic: json['arabic'] as String,
      pronunciation: _text(json['pronunciation']),
      meaning: _text(json['meaning']),
      source: _text(json['source']),
    );
  }

  static LocalText _text(Object? json) {
    final map = json! as Map<String, dynamic>;
    return LocalText(bn: map['bn'] as String, en: map['en'] as String);
  }
}
