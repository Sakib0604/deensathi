import 'package:deensathi/core/error/app_failure.dart';

/// Why "use current location" didn't pick a district.
enum LocationIssue {
  permissionDenied,
  serviceDisabled,
  outsideBangladesh,
  failed;

  static LocationIssue fromFailure(FailureType type) => switch (type) {
    FailureType.locationPermissionDenied => permissionDenied,
    FailureType.locationServiceDisabled => serviceDisabled,
    _ => failed,
  };
}
