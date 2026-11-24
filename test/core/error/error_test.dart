import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/error/error_app.dart';
import 'package:habit_tracker/core/error/exceptions.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/error/network_error_handler.dart';
import 'error_test_helpers.dart';

void main() {
  group('Failure Hierarchy & Equality', () {
    test('Failures with same message are equal via Equatable', () {
      expect(
        const ServerFailure('error'),
        equals(const ServerFailure('error')),
      );
      expect(
        const CacheFailure('error'),
        equals(const CacheFailure('error')),
      );
      expect(
        const NetworkFailure('error'),
        equals(const NetworkFailure('error')),
      );
      expect(
        const TimeoutFailure('error'),
        equals(const TimeoutFailure('error')),
      );
      expect(
        const ParsingFailure('error'),
        equals(const ParsingFailure('error')),
      );
      expect(
        const AuthFailure('error'),
        equals(const AuthFailure('error')),
      );
      expect(
        const ValidationFailure('error'),
        equals(const ValidationFailure('error')),
      );
      expect(
        const UnknownFailure('error'),
        equals(const UnknownFailure('error')),
      );
    });

    test('toMessage() returns user-safe message', () {
      const failure = ServerFailure('Safe message');
      expect(failure.toMessage(), equals('Safe message'));
    });

    test('Preserves cause and stackTrace if provided', () {
      final st = StackTrace.current;
      final cause = Exception('Root cause');
      final failure = ServerFailure('Server failed', cause: cause, stackTrace: st);

      expect(failure.cause, equals(cause));
      expect(failure.stackTrace, equals(st));
      expect(failure.toString(), contains('ServerFailure(Server failed, cause: Exception: Root cause)'));
    });
  });

  group('NetworkErrorHandler.handle mapping', () {
    test('Preserves already existing Failure', () {
      const failure = ServerFailure('Existing failure');
      final result = NetworkErrorHandler.handle(failure);
      expect(result, equals(failure));
    });

    test('Maps SocketException to NetworkFailure', () {
      final error = const SocketException('Network unreachable');
      final result = NetworkErrorHandler.handle(error);
      expect(result, isA<NetworkFailure>());
      expect(result.cause, equals(error));
    });

    test('Maps TimeoutAppException to TimeoutFailure', () {
      const error = TimeoutAppException('Timed out');
      final result = NetworkErrorHandler.handle(error);
      expect(result, isA<TimeoutFailure>());
    });

    test('Maps FormatException and ParsingException to ParsingFailure', () {
      const error = FormatException('Bad JSON');
      final result = NetworkErrorHandler.handle(error);
      expect(result, isA<ParsingFailure>());

      const parsingError = ParsingException('Corrupt');
      final result2 = NetworkErrorHandler.handle(parsingError);
      expect(result2, isA<ParsingFailure>());
    });

    test('Maps ValidationException to ValidationFailure', () {
      const error = ValidationException('Invalid habit name');
      final result = NetworkErrorHandler.handle(error);
      expect(result, isA<ValidationFailure>());
      expect(result.message, equals('Invalid habit name'));
    });

    test('Maps CacheException to CacheFailure', () {
      const error = CacheException('Disk full');
      final result = NetworkErrorHandler.handle(error);
      expect(result, isA<CacheFailure>());
      expect(result.message, equals('Disk full'));
    });

    test('Maps AuthException to AuthFailure', () {
      const error = AuthException('Unauthorized');
      final result = NetworkErrorHandler.handle(error);
      expect(result, isA<AuthFailure>());
      expect(result.message, equals('Unauthorized'));
    });

    test('Fails fast on AssertionError', () {
      expect(
        () => NetworkErrorHandler.handle(AssertionError('Programmer bug')),
        throwsA(isA<AssertionError>()),
      );
    });
  });

  group('NetworkErrorHandler.guard and guardSync', () {
    test('guard returns Right on success', () async {
      final result = await NetworkErrorHandler.guard(() async => 42);
      expect(result, isRightValue(42));
    });

    test('guard catches Exception and returns Left with mapped Failure', () async {
      final result = await NetworkErrorHandler.guard<int>(() async {
        throw const CacheException('DB read error');
      });
      expect(result, isLeftFailure<CacheFailure>('DB read error'));
    });

    test('guard rethrows AssertionError fail-fast', () async {
      expect(
        () => NetworkErrorHandler.guard<int>(() async {
          assert(false, 'Should fail fast');
          return 0;
        }),
        throwsA(isA<AssertionError>()),
      );
    });

    test('guardSync returns Right on success', () {
      final result = NetworkErrorHandler.guardSync(() => 'hello');
      expect(result, isRightValue('hello'));
    });

    test('guardSync returns Left on caught Exception', () {
      final result = NetworkErrorHandler.guardSync<String>(() {
        throw const ServerException('Remote failed');
      });
      expect(result, isLeftFailure<ServerFailure>('Remote failed'));
    });
  });

  group('ErrorApp widget', () {
    testWidgets('renders error message', (tester) async {
      await tester.pumpWidget(
        const ErrorApp(error: 'Database connection failed'),
      );
      expect(find.text('An error occurred'), findsOneWidget);
      expect(find.text('Database connection failed'), findsOneWidget);
      expect(find.text('Restart'), findsOneWidget);
    });
  });
}
