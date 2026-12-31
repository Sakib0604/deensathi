import 'package:deensathi/features/home/domain/repositories/closed_cards_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Set in `bootstrap()`, because it reads shared_preferences.
final closedCardsRepositoryProvider = Provider<ClosedCardsRepository>(
  (ref) => throw UnimplementedError(
    'closedCardsRepositoryProvider is set in bootstrap()',
  ),
);
