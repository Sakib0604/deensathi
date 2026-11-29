import 'package:deensathi/features/tasbih/domain/repositories/tasbih_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Set in `bootstrap()` once shared_preferences is ready.
final tasbihRepositoryProvider = Provider<TasbihRepository>(
  (ref) => throw UnimplementedError(
    'tasbihRepositoryProvider is set in bootstrap()',
  ),
);
