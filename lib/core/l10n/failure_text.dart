import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/l10n/app_localizations.dart';

extension FailureText on AppLocalizations {
  /// What to tell the user about a failure, in plain words.
  String failureText(FailureType? type) => switch (type) {
    FailureType.noInternet => errorNoInternet,
    FailureType.timeout => errorTimeout,
    FailureType.serverBusy => errorServerBusy,
    _ => errorGeneric,
  };
}
