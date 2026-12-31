import 'package:deensathi/core/error/result.dart';

/// Which announcement the user closed; only on this device.
abstract interface class ClosedAnnouncementRepository {
  /// Null when none was closed yet.
  Result<String?> read();
  Future<Result<void>> save(String id);
}
