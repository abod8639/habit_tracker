import 'dart:async';
import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/services/gemini_service.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'exceptions.dart';
import 'failures.dart';

/// Centralized error handler and mapper for network, service, and data operations.
/// Prevents unhandled exceptions, converts low-level system errors to user-safe [Failure]s,
/// preserves stack traces and root causes, and provides unified try-catch guarding.
class NetworkErrorHandler {
  NetworkErrorHandler._();

  /// Centralized mapping of any caught exception/error into an architectural [Failure]
  static Failure handle(Object error, [StackTrace? stackTrace]) {
    // Fail-fast on programmer assertion bugs
    if (error is AssertionError) {
      Error.throwWithStackTrace(error, stackTrace ?? StackTrace.current);
    }

    AppLogger.error(
      'Handling error: $error',
      tag: 'NetworkErrorHandler',
      error: error,
      stackTrace: stackTrace,
    );

    if (error is Failure) {
      return error;
    }

    if (error is SocketException) {
      return NetworkFailure(
        'No Internet Connection. Please check your network.',
        error,
        stackTrace,
      );
    }

    if (error is TimeoutException || error is TimeoutAppException) {
      return TimeoutFailure(
        'Request timed out. Please check your connection and try again.',
        error,
        stackTrace,
      );
    }

    if (error is FormatException || error is ParsingException) {
      return ParsingFailure(
        'Invalid or corrupted data payload.',
        error,
        stackTrace,
      );
    }

    if (error is ValidationException) {
      return ValidationFailure(
        error.message,
        cause: error,
        stackTrace: stackTrace,
      );
    }

    if (error is NetworkException) {
      return NetworkFailure(
        error.message ?? 'Network connection error',
        error,
        stackTrace,
      );
    }

    if (error is CacheException) {
      return CacheFailure(
        error.message,
        cause: error,
        stackTrace: stackTrace,
      );
    }

    if (error is AuthException) {
      return AuthFailure(
        error.message,
        cause: error,
        stackTrace: stackTrace,
      );
    }

    final errorStr = error.toString().toLowerCase();

    if (errorStr.contains('sqlite') ||
        errorStr.contains('database') ||
        errorStr.contains('drift') ||
        errorStr.contains('disk i/o')) {
      return CacheFailure(
        'Database error: ${error.toString()}',
        cause: error,
        stackTrace: stackTrace,
      );
    }

    // Direct Firebase Auth error classification with localized safe messages
    try {
      if (errorStr.contains('user-not-found')) {
        return AuthFailure(
          S.current.authErrorUserNotFound,
          cause: error,
          stackTrace: stackTrace,
        );
      }
      if (errorStr.contains('wrong-password') ||
          errorStr.contains('invalid-credential')) {
        return AuthFailure(
          S.current.authErrorWrongPassword,
          cause: error,
          stackTrace: stackTrace,
        );
      }
      if (errorStr.contains('email-already-in-use')) {
        return AuthFailure(
          S.current.authErrorEmailInUse,
          cause: error,
          stackTrace: stackTrace,
        );
      }
      if (errorStr.contains('invalid-email')) {
        return AuthFailure(
          S.current.authErrorInvalidEmail,
          cause: error,
          stackTrace: stackTrace,
        );
      }
      if (errorStr.contains('weak-password')) {
        return AuthFailure(
          S.current.authErrorWeakPassword,
          cause: error,
          stackTrace: stackTrace,
        );
      }
      if (errorStr.contains('too-many-requests')) {
        return AuthFailure(
          S.current.authErrorTooManyRequests,
          cause: error,
          stackTrace: stackTrace,
        );
      }
      if (errorStr.contains('network-request-failed')) {
        return AuthFailure(
          S.current.authErrorNetworkFailed,
          cause: error,
          stackTrace: stackTrace,
        );
      }
    } catch (_) {
      // Fallback if S.current is not initialized in tests or early boot
      return AuthFailure(
        'Authentication failed. Please check your credentials.',
        cause: error,
        stackTrace: stackTrace,
      );
    }

    if (error is ServerException) {
      return ServerFailure(
        error.message,
        cause: error,
        stackTrace: stackTrace,
      );
    }

    if (error is GeminiException) {
      return ServerFailure(
        error.message,
        cause: error,
        stackTrace: stackTrace,
      );
    }

    if (errorStr.contains('socket') ||
        errorStr.contains('network') ||
        errorStr.contains('connection refused') ||
        errorStr.contains('failed host lookup') ||
        errorStr.contains('clientexception')) {
      return NetworkFailure(
        'Unable to connect to server. Please check your connection.',
        error,
        stackTrace,
      );
    }

    if (errorStr.contains('timeout') || errorStr.contains('timed out')) {
      return TimeoutFailure(
        'Connection timed out. Please try again.',
        error,
        stackTrace,
      );
    }

    if (GeminiService.isHighDemandError(error) ||
        errorStr.contains('high demand') ||
        errorStr.contains('spikes in demand') ||
        errorStr.contains('overloaded') ||
        errorStr.contains('503') ||
        errorStr.contains('temporarily unavailable')) {
      return ServerFailure(
        'The AI model is currently experiencing high demand. Please try again in a moment.',
        cause: error,
        stackTrace: stackTrace,
      );
    }

    if (errorStr.contains('quota') ||
        errorStr.contains('limit') ||
        errorStr.contains('429') ||
        errorStr.contains('resource exhausted')) {
      return ServerFailure(
        'Service rate limit reached. Please wait a moment and try again.',
        cause: error,
        stackTrace: stackTrace,
      );
    }

    final safeMessage = GeminiService.getErrorMessage(error);
    return ServerFailure(
      safeMessage,
      cause: error,
      stackTrace: stackTrace,
    );
  }

  /// Guards an asynchronous operation, returning [Right(T)] on success or [Left(Failure)] on error.
  static Future<Either<Failure, T>> guard<T>(
    Future<T> Function() action,
  ) async {
    try {
      final result = await action();
      return Right(result);
    } on AssertionError {
      rethrow;
    } catch (e, stack) {
      return Left(handle(e, stack));
    }
  }

  /// Guards a synchronous operation, returning [Right(T)] on success or [Left(Failure)] on error.
  static Either<Failure, T> guardSync<T>(
    T Function() action,
  ) {
    try {
      final result = action();
      return Right(result);
    } on AssertionError {
      rethrow;
    } catch (e, stack) {
      return Left(handle(e, stack));
    }
  }
}
