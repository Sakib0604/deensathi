import 'dart:async';

import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

/// Firebase Remote Config. Starts from the built-in defaults, fetches in the
/// background on open, and applies live updates while the app runs. Network
/// problems are ignored: the last good (or default) values stay active.
class FirebaseRemoteConfigSource implements RemoteConfigSource {
  FirebaseRemoteConfigSource._(this._config);

  final FirebaseRemoteConfig _config;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  StreamSubscription<RemoteConfigUpdate>? _live;

  /// Sets defaults (no network), then refreshes in the background.
  static Future<FirebaseRemoteConfigSource> start({
    required Map<String, String> defaults,
    required Duration minimumFetchInterval,
  }) async {
    final source = FirebaseRemoteConfigSource._(FirebaseRemoteConfig.instance);
    try {
      await source._config.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: minimumFetchInterval,
        ),
      );
      await source._config.setDefaults(defaults);
    } on Object {
      // Defaults still apply through FeatureFlags if this fails.
    }
    unawaited(source._fetch());
    source._listen();
    return source;
  }

  @override
  Map<String, String> current() {
    try {
      return {
        for (final entry in _config.getAll().entries)
          entry.key: entry.value.asString(),
      };
    } on Object {
      return const {};
    }
  }

  @override
  Stream<void> get changes => _changes.stream;

  Future<void> _fetch() async {
    try {
      await _config.fetchAndActivate();
      _changes.add(null);
    } on Object {
      // Offline or quota: keep the active values.
    }
  }

  void _listen() {
    try {
      _live = _config.onConfigUpdated.listen((_) async {
        try {
          await _config.activate();
          _changes.add(null);
        } on Object {
          // Keep the active values.
        }
      }, onError: (Object _) {});
    } on Object {
      _live = null;
    }
  }

  Future<void> dispose() async {
    await _live?.cancel();
    await _changes.close();
  }
}
