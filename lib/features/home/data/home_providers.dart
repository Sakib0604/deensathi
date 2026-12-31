import 'package:deensathi/features/home/domain/repositories/closed_announcement_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Set in `bootstrap()`, because it reads shared_preferences.
final closedAnnouncementRepositoryProvider =
    Provider<ClosedAnnouncementRepository>(
      (ref) => throw UnimplementedError(
        'closedAnnouncementRepositoryProvider is set in bootstrap()',
      ),
    );
