import 'package:deensathi/features/khatm/domain/repositories/khatm_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Set in `bootstrap()` once shared_preferences is ready.
final khatmRepositoryProvider = Provider<KhatmRepository>(
  (ref) =>
      throw UnimplementedError('khatmRepositoryProvider is set in bootstrap()'),
);
