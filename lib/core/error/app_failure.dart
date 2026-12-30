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

  /// Someone else changed it first; showing the newest state is enough.
  conflict,

  /// The user already has as many as allowed.
  limitReached,
  locationPermissionDenied,
  locationServiceDisabled,
  unknown;

  /// The server answered and said no; trying the same again won't help.
  bool get isRefusal => this == forbidden || this == unauthorized;
}

class AppFailure implements Exception {
  const AppFailure(this.type, {this.message, this.statusCode});

  final FailureType type;
  final String? message;
  final int? statusCode;

  @override
  String toString() => 'AppFailure($type, status: $statusCode, $message)';
}
