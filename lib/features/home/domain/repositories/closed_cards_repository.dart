import 'package:deensathi/core/error/result.dart';

enum HomeCard { announcement, installHint }

/// Which Home cards the user closed; only on this device.
abstract interface class ClosedCardsRepository {
  /// What the card showed when it was closed; null when it never was.
  Result<String?> read(HomeCard card);
  Future<Result<void>> save(HomeCard card, String id);
}
