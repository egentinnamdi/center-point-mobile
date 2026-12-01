import '../error/failures.dart';

/// Sealed functional result type (`Success<T>` | `Err<T>`) enforcing explicit
/// error handling across Repositories, UseCases, and Presentation controllers.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Err<T>;

  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(Failure failure) onFailure,
  }) {
    final self = this;
    return switch (self) {
      Success<T>(value: final data) => onSuccess(data),
      Err<T>(failure: final err) => onFailure(err),
    };
  }
}

final class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}
