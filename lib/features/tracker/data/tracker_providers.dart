import 'package:deensathi/core/firestore/firestore_document_store.dart';
import 'package:deensathi/features/tracker/data/repositories/firestore_tracker_sync_repository.dart';
import 'package:deensathi/features/tracker/domain/repositories/tracker_repository.dart';
import 'package:deensathi/features/tracker/domain/repositories/tracker_sync_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Set in `bootstrap()` once shared_preferences is ready.
final trackerRepositoryProvider = Provider<TrackerRepository>(
  (ref) => throw UnimplementedError(
    'trackerRepositoryProvider is set in bootstrap()',
  ),
);

final trackerSyncRepositoryProvider = Provider<TrackerSyncRepository>(
  (ref) => FirestoreTrackerSyncRepository(ref.watch(documentStoreProvider)),
);
