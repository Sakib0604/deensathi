import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_log.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_sync.dart';

/// The Ramadan tracker log. On the device only: it reveals religious
/// practice, so it never leaves the phone unless sync is switched on.
abstract interface class TrackerRepository {
  Result<TrackerLog> readLog();

  Future<Result<void>> saveLog(TrackerLog log);

  Result<TrackerSync> readSync();

  Future<Result<void>> saveSync(TrackerSync sync);
}
