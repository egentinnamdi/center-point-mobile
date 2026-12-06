/// Exceptions thrown by DataSources in the Data layer before being mapped
/// to domain [Failure]s inside Repository implementations.
sealed class AppException implements Exception {
  const AppException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;
  final String? code;

  @override
  String toString() =>
      '$runtimeType(statusCode: $statusCode, code: $code, message: $message)';
}

final class ServerException extends AppException {
  const ServerException(super.message, {super.statusCode, super.code});
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException(super.message, {super.statusCode = 401, super.code});
}

final class NetworkException extends AppException {
  const NetworkException([
    super.message = 'Unable to reach Center Point servers. Check your connection.',
  ]);
}

final class CacheException extends AppException {
  const CacheException([super.message = 'Local storage access failed.']);
}

final class ValidationException extends AppException {
  const ValidationException(super.message, {super.statusCode = 400, super.code});
}
