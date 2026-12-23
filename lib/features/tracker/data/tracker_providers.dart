import 'package:deensathi/features/tracker/domain/repositories/tracker_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Set in `bootstrap()` once shared_preferences is ready.
final trackerRepositoryProvider = Provider<TrackerRepository>(
  (ref) => throw UnimplementedError(
    'trackerRepositoryProvider is set in bootstrap()',
  ),
);
