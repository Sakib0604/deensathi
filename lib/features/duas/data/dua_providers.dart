import 'package:deensathi/features/duas/data/repositories/asset_dua_repository.dart';
import 'package:deensathi/features/duas/domain/repositories/dua_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final duaRepositoryProvider = Provider<DuaRepository>(
  (ref) => AssetDuaRepository(
    loadJson: () => rootBundle.loadString(AssetDuaRepository.assetPath),
  ),
);
