import 'package:deensathi/core/error/app_failure.dart';

/// What every repository method returns: either [Ok] with a value or [Err]
/// with an [AppFailure]. Repositories never throw to their callers.
sealed class Result<T> {
  const Result();

  R fold<R>({
    required R Function(T value) onOk,
    required R Function(AppFailure failure) onErr,
  }) {
    return switch (this) {
      Ok<T>(:final value) => onOk(value),
      Err<T>(:final failure) => onErr(failure),
    };
  }

  /// Returns the value or throws the failure. Use inside Riverpod
  /// AsyncNotifiers, where a thrown failure becomes an `AsyncError` state.
  T getOrThrow() => fold(onOk: (v) => v, onErr: (f) => throw f);
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final AppFailure failure;
}
