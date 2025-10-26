import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final int? code;

  const Failure({required this.message, this.code});

  @override
  List<Object?> get props => [message, code];
}

// Network Failures
class NetworkFailure extends Failure {
  const NetworkFailure({required super.message, super.code});
}

class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.code});
}

class TimeoutFailure extends Failure {
  const TimeoutFailure({required super.message, super.code});
}

// Authentication Failures
class AuthenticationFailure extends Failure {
  const AuthenticationFailure({required super.message, super.code});
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({required super.message, super.code});
}

class TokenExpiredFailure extends Failure {
  const TokenExpiredFailure({required super.message, super.code});
}

// Validation Failures
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.code});
}

// Cache Failures
class CacheFailure extends Failure {
  const CacheFailure({required super.message, super.code});
}

// Unknown Failures
class UnknownFailure extends Failure {
  const UnknownFailure({required super.message, super.code});
}