import 'package:deensathi/features/quran/data/repositories/asset_quran_repository.dart';
import 'package:deensathi/features/quran/domain/repositories/quran_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bundled text via the asset bundle (cache off: files are read once each).
final quranRepositoryProvider = Provider<QuranRepository>(
  (ref) => AssetQuranRepository(
    loadString: (path) => rootBundle.loadString(path, cache: false),
  ),
);

/// Set in `bootstrap()` once shared_preferences is ready.
final quranPrefsRepositoryProvider = Provider<QuranPrefsRepository>(
  (ref) => throw UnimplementedError(
    'quranPrefsRepositoryProvider is set in bootstrap()',
  ),
);
