import 'dart:async';

import 'package:deensathi/core/auth/auth_providers.dart';
import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/features/tracker/data/tracker_providers.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_log.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_sync.dart';
import 'package:deensathi/features/tracker/presentation/controllers/tracker_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum TrackerSyncStatus {
  off,
  syncing,
  synced,

  /// Something isn't online yet (usually no internet); tried again with the
  /// next tick and whenever the app is opened.
  waiting,
}

/// Keeps the tracker in step with the user's other phones, once they have
/// switched it on. Reads only when the app is opened, so it stays within the
/// free limits; a tick is one small write a moment later.
class TrackerSyncController extends Notifier<TrackerSyncStatus> {
  static const Duration sendDelay = Duration(seconds: 3);
  static const Duration readAgainAfter = Duration(minutes: 15);

  Timer? _sendTimer;
  Future<void>? _running;
  DateTime? _readAt;

  @override
  TrackerSyncStatus build() {
    ref.onDispose(() => _sendTimer?.cancel());
    return _memory.isOn ? TrackerSyncStatus.waiting : TrackerSyncStatus.off;
  }

  TrackerSync get _memory => ref
      .read(trackerRepositoryProvider)
      .readSync()
      .fold(onOk: (s) => s, onErr: (_) => const TrackerSync());

  Future<void> _remember(TrackerSync sync) =>
      ref.read(trackerRepositoryProvider).saveSync(sync);

  /// Null when nothing may be sent or read now.
  String? get _uid {
    final auth = ref.read(authRepositoryProvider);
    return _memory.isOn &&
            ref.read(featureFlagsProvider).trackerSync &&
            auth.googleEmail != null
        ? auth.currentUid
        : null;
  }

  /// Adds the ticks on this phone to the account's.
  Future<Result<void>> turnOn() async {
    final uid = ref.read(authRepositoryProvider).currentUid;
    if (uid == null) return const Err(AppFailure(FailureType.unauthorized));
    final result = await ref.read(trackerSyncRepositoryProvider).turnOn(uid);
    if (result is Err) return result;
    await _remember(const TrackerSync(isOn: true));
    _readAt = null;
    await sync();
    return const Ok(null);
  }

  /// Stops on every phone and deletes the online copy. What is ticked on the
  /// phones stays.
  Future<Result<void>> turnOff() async {
    _sendTimer?.cancel();
    await _running;
    final uid = ref.read(authRepositoryProvider).currentUid;
    if (uid != null) {
      final result = await ref.read(trackerSyncRepositoryProvider).turnOff(uid);
      if (result is Err) return result;
    }
    await stopHere();
    return const Ok(null);
  }

  /// Stops on this phone only; the online copy stays.
  Future<void> stopHere() async {
    _sendTimer?.cancel();
    await _running;
    state = TrackerSyncStatus.off;
    await _remember(const TrackerSync());
  }

  /// The user ticked or unticked [tick] here. Several in a row go together.
  void changed(Tick tick) {
    final memory = _memory;
    if (!memory.isOn) return;
    unawaited(_remember(memory.withChange(tick)));
    _sendTimer?.cancel();
    _sendTimer = Timer(sendDelay, sendNow);
  }

  /// Sends what is waiting, without reading (free reads are few).
  Future<void> sendNow() async {
    _sendTimer?.cancel();
    if (_memory.changed.isEmpty) return;
    // The copy must be known before anything is taken away from it.
    if (_memory.session == null || _readAt == null) return sync();
    await _exclusively(_send);
  }

  /// When the app comes back: other phones may have changed something.
  Future<void> syncIfOld() async {
    final readAt = _readAt;
    if (readAt == null ||
        state == TrackerSyncStatus.waiting ||
        DateTime.now().difference(readAt) > readAgainAfter) {
      await sync();
    }
  }

  Future<void> sync() => _exclusively((uid) async {
    final result = await ref.read(trackerSyncRepositoryProvider).read(uid);
    if (!ref.mounted) return;
    switch (result) {
      case Err():
        state = TrackerSyncStatus.waiting;
      case Ok(value: null):
        // Switched off, or the account deleted, on another phone.
        state = TrackerSyncStatus.off;
        await _remember(const TrackerSync());
      case Ok(value: final online?):
        // Read now, not before waiting: the user may have ticked meanwhile.
        final local = ref.read(trackerRepositoryProvider);
        if (local.readLog() case Ok(value: final log)) {
          final (merged, memory) = online.mergeInto(log, _memory);
          _readAt = DateTime.now();
          final saved = [local.saveLog(merged), _remember(memory)];
          ref.read(trackerControllerProvider.notifier).show(merged);
          await Future.wait(saved);
          await _send(uid);
        } else {
          // An unreadable log mustn't delete the online one.
          state = TrackerSyncStatus.waiting;
        }
    }
  });

  Future<void> _send(String uid) async {
    final repository = ref.read(trackerRepositoryProvider);
    TrackerLog log() => repository.readLog().fold(
      onOk: (log) => log,
      onErr: (_) => const TrackerLog(),
    );
    final now = log();
    final changes = {for (final t in _memory.changed) t: now.has(t)};
    if (changes.isNotEmpty) {
      final result = await ref
          .read(trackerSyncRepositoryProvider)
          .send(uid, changes);
      if (!ref.mounted) return;
      if (result case Err(:final failure)) {
        // Perhaps switched off on another phone: the next read tells.
        if (failure.type.isRefusal) _readAt = null;
        state = TrackerSyncStatus.waiting;
        return;
      }
      await _remember(_memory.afterSending(changes, log()));
    }
    if (ref.mounted) state = TrackerSyncStatus.synced;
  }

  /// One at a time, and only while syncing is possible.
  Future<void> _exclusively(Future<void> Function(String uid) action) async {
    while (_running != null) {
      await _running;
    }
    if (!ref.mounted) return;
    final uid = _uid;
    if (uid == null) return;
    state = TrackerSyncStatus.syncing;
    final done = Completer<void>();
    _running = done.future;
    try {
      await action(uid);
    } finally {
      _running = null;
      done.complete();
    }
  }
}

final trackerSyncProvider =
    NotifierProvider<TrackerSyncController, TrackerSyncStatus>(
      TrackerSyncController.new,
    );
