class AppException implements Exception {
  final String message;
  final int? code;

  const AppException({required this.message, this.code});

  @override
  String toString() => 'AppException: $message (Code: $code)';
}

class NetworkException extends AppException {
  const NetworkException({required super.message, super.code});
}

class ServerException extends AppException {
  const ServerException({required super.message, super.code});
}

class TimeoutException extends AppException {
  const TimeoutException({required super.message, super.code});
}

class AuthenticationException extends AppException {
  const AuthenticationException({required super.message, super.code});
}

class UnauthorizedException extends AppException {
  const UnauthorizedException({required super.message, super.code});
}

class TokenExpiredException extends AppException {
  const TokenExpiredException({required super.message, super.code});
}

class ValidationException extends AppException {
  const ValidationException({required super.message, super.code});
}

class CacheException extends AppException {
  const CacheException({required super.message, super.code});
}

class UnknownException extends AppException {
  const UnknownException({required super.message, super.code});
}