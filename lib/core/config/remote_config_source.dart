import 'dart:async';

/// Where raw remote values come from. Only `FeatureFlags` reads this.
abstract interface class RemoteConfigSource {
  /// Active values right now (defaults until a fetch succeeds).
  Map<String, String> current();

  /// Fires after new values are activated (fetch on open, live updates).
  Stream<void> get changes;
}

/// Fixed values: tests, and the app before Firebase is ready.
class StaticRemoteConfigSource implements RemoteConfigSource {
  const StaticRemoteConfigSource([this.values = const {}]);

  final Map<String, String> values;

  @override
  Map<String, String> current() => values;

  @override
  Stream<void> get changes => const Stream.empty();
}
