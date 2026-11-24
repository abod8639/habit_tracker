import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/error/exceptions.dart';
import 'package:habit_tracker/core/error/failures.dart';

export 'package:flutter_riverpod/misc.dart'
    show Override, ProviderBase, ProviderException;

// ---------------------------------------------------------------------------
// Shared Test Fixtures & Fakes
// ---------------------------------------------------------------------------

const testServerFailure = ServerFailure('Test server error');
const testCacheFailure = CacheFailure('Test cache error');
const testNetworkFailure = NetworkFailure('Test network error');
const testTimeoutFailure = TimeoutFailure('Test timeout error');
const testParsingFailure = ParsingFailure('Test parsing error');
const testAuthFailure = AuthFailure('Test auth error');
const testValidationFailure = ValidationFailure('Test validation error');
const testUnknownFailure = UnknownFailure('Test unknown error');

const testServerException = ServerException('Test server exception');
const testCacheException = CacheException('Test cache exception');
const testNetworkException = NetworkException('Test network exception');
const testAuthException = AuthException('Test auth exception');
const testTimeoutException = TimeoutAppException('Test timeout exception');
const testParsingException = ParsingException('Test parsing exception');
const testValidationException = ValidationException('Test validation exception');
const testUnknownException = UnknownException('Test unknown exception');

// ---------------------------------------------------------------------------
// Riverpod Test Helpers & Observers
// ---------------------------------------------------------------------------

class ProviderFailureRecord {
  final ProviderObserverContext context;
  final Object error;
  final StackTrace stackTrace;

  const ProviderFailureRecord({
    required this.context,
    required this.error,
    required this.stackTrace,
  });
}

class ProviderUpdateRecord {
  final ProviderObserverContext context;
  final Object? previousValue;
  final Object? newValue;

  const ProviderUpdateRecord({
    required this.context,
    required this.previousValue,
    required this.newValue,
  });
}

/// A comprehensive [ProviderObserver] that tracks failures and state transitions.
base class TestProviderObserver extends ProviderObserver {
  final List<ProviderFailureRecord> failures = [];
  final List<ProviderUpdateRecord> updates = [];

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    failures.add(
      ProviderFailureRecord(
        context: context,
        error: error,
        stackTrace: stackTrace,
      ),
    );
  }

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    updates.add(
      ProviderUpdateRecord(
        context: context,
        previousValue: previousValue,
        newValue: newValue,
      ),
    );
  }

  void reset() {
    failures.clear();
    updates.clear();
  }
}

/// Helper function to construct a test [ProviderContainer] with automatic disposal.
ProviderContainer createTestContainer({
  List<Override> overrides = const [],
  List<ProviderObserver>? observers,
  ProviderContainer? parent,
}) {
  final container = ProviderContainer(
    overrides: overrides,
    observers: observers,
    parent: parent,
  );
  addTearDown(container.dispose);
  return container;
}

// ---------------------------------------------------------------------------
// Custom Test Matchers
// ---------------------------------------------------------------------------

/// Matches an [Either] that is [Left] containing a [Failure] of type [F],
/// optionally verifying [message].
Matcher isLeftFailure<F extends Failure>([String? message]) {
  return _LeftFailureMatcher<F>(message);
}

class _LeftFailureMatcher<F extends Failure> extends Matcher {
  final String? expectedMessage;

  const _LeftFailureMatcher(this.expectedMessage);

  @override
  bool matches(dynamic item, Map matchState) {
    if (item is! Either) return false;
    return item.fold(
      (left) {
        if (left is! F) return false;
        if (expectedMessage != null && left.message != expectedMessage) {
          return false;
        }
        return true;
      },
      (right) => false,
    );
  }

  @override
  Description describe(Description description) {
    var desc = description.add('an Either.Left with Failure of type $F');
    if (expectedMessage != null) {
      desc = desc.add(' and message "$expectedMessage"');
    }
    return desc;
  }
}

/// Matches an [Either] that is [Right], optionally verifying the value.
Matcher isRightValue([dynamic expectedValue]) {
  return _RightValueMatcher(expectedValue);
}

class _RightValueMatcher extends Matcher {
  final dynamic expectedValue;

  const _RightValueMatcher(this.expectedValue);

  @override
  bool matches(dynamic item, Map matchState) {
    if (item is! Either) return false;
    return item.fold(
      (left) => false,
      (right) {
        if (expectedValue != null) {
          return right == expectedValue;
        }
        return true;
      },
    );
  }

  @override
  Description describe(Description description) {
    if (expectedValue != null) {
      return description.add('an Either.Right with value $expectedValue');
    }
    return description.add('an Either.Right');
  }
}

/// Matches an [AsyncValue] that is in [AsyncError] state.
Matcher isAsyncErrorWith({Type? errorType, String? message}) {
  return _AsyncErrorMatcher(errorType: errorType, message: message);
}

class _AsyncErrorMatcher extends Matcher {
  final Type? errorType;
  final String? message;

  const _AsyncErrorMatcher({this.errorType, this.message});

  @override
  bool matches(dynamic item, Map matchState) {
    if (item is! AsyncError) return false;
    if (errorType != null && item.error.runtimeType != errorType) {
      return false;
    }
    if (message != null && item.error.toString() != message) {
      return false;
    }
    return true;
  }

  @override
  Description describe(Description description) {
    return description.add(
      'an AsyncError with errorType: $errorType, message: $message',
    );
  }
}
