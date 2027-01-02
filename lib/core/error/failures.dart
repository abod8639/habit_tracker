import 'package:equatable/equatable.dart';

/// Base class for all domain and architectural failures in the application.
///
/// Encapsulates a user-safe [message], optional low-level [cause],
/// and preserved [stackTrace] for diagnostic observability.
sealed class Failure extends Equatable {
  final String message;
  final Object? cause;
  final StackTrace? stackTrace;

  const Failure(
    this.message, {
    this.cause,
    this.stackTrace,
  });

  /// User-safe message representation.
  String toMessage() => message;

  @override
  List<Object?> get props => [message, cause];

  @override
  String toString() {
    if (cause != null) {
      return '$runtimeType($message, cause: $cause)';
    }
    return '$runtimeType($message)';
  }
}

class ServerFailure extends Failure {
  const ServerFailure(
    super.message, {
    super.cause,
    super.stackTrace,
  });
}

class CacheFailure extends Failure {
  const CacheFailure(
    super.message, {
    super.cause,
    super.stackTrace,
  });
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'No Internet Connection',
    Object? cause,
    StackTrace? stackTrace,
  ]) : super(cause: cause, stackTrace: stackTrace);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([
    super.message = 'Connection timed out. Please try again.',
    Object? cause,
    StackTrace? stackTrace,
  ]) : super(cause: cause, stackTrace: stackTrace);
}

class ParsingFailure extends Failure {
  const ParsingFailure([
    super.message = 'Failed to process response data.',
    Object? cause,
    StackTrace? stackTrace,
  ]) : super(cause: cause, stackTrace: stackTrace);
}

class AuthFailure extends Failure {
  const AuthFailure(
    super.message, {
    super.cause,
    super.stackTrace,
  });
}

class ValidationFailure extends Failure {
  const ValidationFailure(
    super.message, {
    super.cause,
    super.stackTrace,
  });
}

class UnknownFailure extends Failure {
  const UnknownFailure([
    super.message = 'An unexpected error occurred.',
    Object? cause,
    StackTrace? stackTrace,
  ]) : super(cause: cause, stackTrace: stackTrace);
}

/// Typed failure categories dedicated to the GitHub self-update pipeline.
/// Kept isolated from [GeminiService] error mappings so AI messages never leak into updates.
enum AppUpdateErrorType {
  network,
  timeout,
  rateLimited,
  noReleases,
  server,
  parsing,
  invalidUrl,
  diskSpace,
  cancelled,
  checksumMismatch,
  invalidApk,
  packageMismatch,
  signatureMismatch,
  fileNotFound,
  installFailed,
  unknown,
}

class AppUpdateFailure extends Failure {
  final AppUpdateErrorType type;
  final DateTime? retryAfter;

  const AppUpdateFailure({
    required this.type,
    required String message,
    this.retryAfter,
    super.cause,
    super.stackTrace,
  }) : super(message);

  @override
  List<Object?> get props => [type, message, retryAfter, cause];
}
