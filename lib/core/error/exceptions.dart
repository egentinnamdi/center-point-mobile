/// Exceptions thrown by DataSources in the Data layer before being mapped
/// to domain [Failure]s inside Repository implementations.
sealed class AppException implements Exception {
  const AppException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;
}

final class ServerException extends AppException {
  const ServerException(super.message, {super.statusCode});
}

final class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection.']);
}

final class CacheException extends AppException {
  const CacheException([super.message = 'Local storage access failed.']);
}

final class ValidationException extends AppException {
  const ValidationException(super.message);
}
