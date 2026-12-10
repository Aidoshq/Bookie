sealed class ApiException implements Exception {
  const ApiException();
}

final class NoConnectionException extends ApiException {
  const NoConnectionException();
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

final class NotFoundException extends ApiException {
  const NotFoundException();
}

final class ServerException extends ApiException {
  final int status;
  const ServerException(this.status);
}

final class BadResponseException extends ApiException {
  final String message;
  const BadResponseException(this.message);
}

final class RequestException extends ApiException {
  final int status;
  const RequestException(this.status);
}

String errorText(ApiException error) => switch (error) {
  NoConnectionException() => 'Offline. Check your connection.',
  UnauthorizedException() => 'Sign in again.',
  NotFoundException() => 'Item not found.',
  ServerException(:final status) => 'Server error ($status).',
  BadResponseException(:final message) => 'Invalid data: $message',
  RequestException(:final status) => 'Request failed ($status).',
};
