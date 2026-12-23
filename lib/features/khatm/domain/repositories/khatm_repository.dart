import 'package:deensathi/core/error/result.dart';

/// Pages read per calendar date. Dates (not Ramadan day numbers) are stored
/// so an announced change of the Ramadan start keeps the record correct.
abstract interface class KhatmRepository {
  Result<Map<DateTime, int>> readLog();

  Future<Result<void>> saveLog(Map<DateTime, int> log);
}
