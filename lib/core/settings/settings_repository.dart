import 'package:deensathi/core/error/result.dart';
import 'package:deensathi/core/settings/app_settings.dart';

abstract interface class SettingsRepository {
  /// Saved settings, or defaults on first launch.
  Result<AppSettings> read();

  Future<Result<void>> save(AppSettings settings);
}
