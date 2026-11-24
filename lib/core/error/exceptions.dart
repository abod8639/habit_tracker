/// Base exceptions representing recoverable operational failures across the app.
library;

class ServerException implements Exception {
  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  const ServerException(
    this.message, {
    this.cause,
    this.stackTrace,
  });

  @override
  String toString() => message;
}

class CacheException implements Exception {
  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  const CacheException(
    this.message, {
    this.cause,
    this.stackTrace,
  });

  @override
  String toString() => message;
}

class NetworkException implements Exception {
  final String? message;
  final Object? cause;
  final StackTrace? stackTrace;

  const NetworkException([
    this.message,
    this.cause,
    this.stackTrace,
  ]);

  @override
  String toString() => message ?? 'NetworkException';
}

class AuthException implements Exception {
  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  const AuthException(
    this.message, {
    this.cause,
    this.stackTrace,
  });

  @override
  String toString() => message;
}

class TimeoutAppException implements Exception {
  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  const TimeoutAppException([
    this.message = 'Operation timed out',
    this.cause,
    this.stackTrace,
  ]);

  @override
  String toString() => message;
}

class ParsingException implements Exception {
  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  const ParsingException([
    this.message = 'Failed to process data payload',
    this.cause,
    this.stackTrace,
  ]);

  @override
  String toString() => message;
}

class ValidationException implements Exception {
  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  const ValidationException(
    this.message, {
    this.cause,
    this.stackTrace,
  });

  @override
  String toString() => message;
}

class UnknownException implements Exception {
  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  const UnknownException([
    this.message = 'An unknown exception occurred',
    this.cause,
    this.stackTrace,
  ]);

  @override
  String toString() => message;
}
