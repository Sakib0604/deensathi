import 'dart:async';

import 'package:deensathi/core/config/feature_flags.dart';
import 'package:deensathi/features/tracker/data/tracker_providers.dart';
import 'package:deensathi/features/tracker/domain/entities/tracker_sync.dart';
import 'package:deensathi/features/tracker/presentation/controllers/tracker_sync_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Syncs when the app is opened, comes back or goes away. Watched by the app
/// root. Does nothing at all for people who never switched sync on.
final trackerSyncRunnerProvider = Provider<void>((ref) {
  bool isOn() => ref
      .read(trackerRepositoryProvider)
      .readSync()
      .fold(onOk: (s) => s, onErr: (_) => const TrackerSync())
      .isOn;

  void run(Future<void> Function(TrackerSyncController) action) {
    if (isOn()) unawaited(action(ref.read(trackerSyncProvider.notifier)));
  }

  ref.listen(featureFlagsProvider.select((f) => f.trackerSync), (_, on) {
    // Not while the app is being built: syncing changes other providers.
    if (on) scheduleMicrotask(() => run((c) => c.syncIfOld()));
  }, fireImmediately: true);

  final lifecycle = AppLifecycleListener(
    onResume: () => run((c) => c.syncIfOld()),
    onHide: () => run((c) => c.sendNow()),
  );
  ref.onDispose(lifecycle.dispose);
});
