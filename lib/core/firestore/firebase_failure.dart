import 'dart:async';

import 'package:deensathi/core/error/app_failure.dart';
import 'package:firebase_core/firebase_core.dart';

/// Turns whatever a Firebase plugin throws into an [AppFailure].
AppFailure firebaseFailure(Object error) => switch (error) {
  AppFailure() => error,
  TimeoutException() => const AppFailure(FailureType.timeout),
  FirebaseException(:final code, :final plugin) => AppFailure(switch (code) {
    'permission-denied' => FailureType.forbidden,
    'unauthenticated' => FailureType.unauthorized,
    'not-found' => FailureType.notFound,
    'already-exists' || 'aborted' => FailureType.conflict,
    'unavailable' || 'network-request-failed' => FailureType.noInternet,
    'deadline-exceeded' => FailureType.timeout,
    // The free plan's daily limit, until it resets.
    'resource-exhausted' ||
    'quota-exceeded' ||
    'too-many-requests' => FailureType.serverBusy,
    'cancelled' => FailureType.cancelled,
    'internal' || 'data-loss' => FailureType.server,
    _ => FailureType.unknown,
  }, message: '$plugin/$code'),
  _ => AppFailure(FailureType.unknown, message: '$error'),
};
