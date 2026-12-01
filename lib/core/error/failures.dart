/// Pure-Dart domain failures returned across the Domain/Presentation boundary.
sealed class Failure {
  const Failure(this.message);

  final String message;
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;
}

final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Check your internet connection and try again.',
  ]);
}

final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Could not read local session data.']);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
