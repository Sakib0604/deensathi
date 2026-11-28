import 'package:deensathi/core/config/app_flags.dart';
import 'package:deensathi/core/config/remote_config_source.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Set in `bootstrap()` to the Firebase source; tests keep the static one.
final remoteConfigSourceProvider = Provider<RemoteConfigSource>(
  (ref) => const StaticRemoteConfigSource(),
);

/// The only code that reads Remote Config. Screens check e.g.
/// `ref.watch(featureFlagsProvider).groupKhatm`.
class FeatureFlags extends Notifier<AppFlags> {
  @override
  AppFlags build() {
    final source = ref.watch(remoteConfigSourceProvider);
    final subscription = source.changes.listen((_) => state = _read(source));
    ref.onDispose(subscription.cancel);
    return _read(source);
  }

  static AppFlags _read(RemoteConfigSource source) =>
      AppFlags.fromValues({...AppFlags.defaultValues, ...source.current()});
}

final featureFlagsProvider = NotifierProvider<FeatureFlags, AppFlags>(
  FeatureFlags.new,
);
