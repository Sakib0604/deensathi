import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_log.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_sync.dart';

/// The online copy of the tracker, one per account. Only its owner can read
/// it; not even moderators can.
abstract interface class TrackerSyncRepository {
  /// Null when sync is off for the account.
  Future<Result<OnlineTracker?>> read(String uid);

  /// Switches sync on for the account; keeps a copy that is already there.
  Future<Result<void>> turnOn(String uid);

  /// Switches sync off for every phone and deletes the online copy. Safe to
  /// repeat, and works for blocked users and while the feature is off.
  Future<Result<void>> turnOff(String uid);

  /// Sets (true) or takes away (false) single ticks, leaving the others.
  Future<Result<void>> send(String uid, Map<Tick, bool> changes);
}
