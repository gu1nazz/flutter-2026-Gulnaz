/// Every way a request can fail, as a closed set: screens `switch` on it
/// exhaustively, so a new subclass does not compile until every screen
/// handles it.
sealed class ApiException implements Exception {
  const ApiException();
}

/// No answer at all: no network, DNS failure, or the 10-second timeout.
class NoConnectionException extends ApiException {
  const NoConnectionException();

  @override
  String toString() => 'NoConnectionException';
}

/// 401: the token is missing or no longer valid.
class UnauthorizedException extends ApiException {
  const UnauthorizedException();

  @override
  String toString() => 'UnauthorizedException';
}

/// 404: the thing is gone.
class NotFoundException extends ApiException {
  const NotFoundException();

  @override
  String toString() => 'NotFoundException';
}

/// Any other 4xx: the server rejected what we sent.
class RequestRejectedException extends ApiException {
  const RequestRejectedException(this.status);

  final int status;

  @override
  String toString() => 'RequestRejectedException($status)';
}

/// 5xx: their side. Retry may help.
class ServerException extends ApiException {
  const ServerException(this.status);

  final int status;

  @override
  String toString() => 'ServerException($status)';
}

/// An answer we could not read: not JSON, a wrong type, an unexpected status.
/// A bug report, not a Retry.
class BadResponseException extends ApiException {
  const BadResponseException([this.detail]);

  final String? detail;

  @override
  String toString() => 'BadResponseException($detail)';
}
