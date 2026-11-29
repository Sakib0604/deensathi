/// Every error in the app is turned into an [AppFailure] before it reaches
/// the UI. Screens choose a user-facing message from [type]; [message] is for
/// logs and Crashlytics only and is never shown to users.
enum FailureType {
  noInternet,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  serverBusy,
  server,
  cancelled,
  locationPermissionDenied,
  locationServiceDisabled,
  unknown,
}

class AppFailure implements Exception {
  const AppFailure(this.type, {this.message, this.statusCode});

  final FailureType type;
  final String? message;
  final int? statusCode;

  @override
  String toString() => 'AppFailure($type, status: $statusCode, $message)';
}
