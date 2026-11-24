import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/core/utils/click_throttler.dart';
import 'package:habit_tracker/core/utils/keyboard_shortcuts.dart';
import 'package:habit_tracker/core/utils/number_utils.dart';
import 'package:habit_tracker/core/utils/responsive_utils.dart';
import 'package:habit_tracker/core/utils/restart_widget.dart';

void main() {
  group('number_utils tests', () {
    test('normalizeArabicDigits converts Eastern Arabic and Persian numerals', () {
      expect(normalizeArabicDigits('١٢٣٤٥٦٧٨٩٠'), equals('1234567890'));
      expect(normalizeArabicDigits('۱۲۳۴۵۶۷۸۹۰'), equals('1234567890'));
      expect(normalizeArabicDigits('Habit ٥ done'), equals('Habit 5 done'));
    });

    test('tryParseNormalizedNum handles valid digits and locales', () {
      expect(tryParseNormalizedNum('  ٤٢  '), equals(42));
      expect(tryParseNormalizedNum('۳.۱۴'), closeTo(3.14, 0.001));
      expect(tryParseNormalizedNum('100'), equals(100));
      expect(tryParseNormalizedNum(123), equals(123));
    });

    test('tryParseNormalizedNum safely returns null for invalid inputs', () {
      expect(tryParseNormalizedNum(null), isNull);
      expect(tryParseNormalizedNum(''), isNull);
      expect(tryParseNormalizedNum('   '), isNull);
      expect(tryParseNormalizedNum('abc'), isNull);
    });

    test('tryParseNormalizedInt and tryParseNormalizedDouble', () {
      expect(tryParseNormalizedInt('٤٢'), equals(42));
      expect(tryParseNormalizedInt('abc'), isNull);
      expect(tryParseNormalizedDouble('۳.۵'), equals(3.5));
      expect(tryParseNormalizedDouble(null), isNull);
    });
  });

  group('ClickThrottler tests', () {
    test('Throws ArgumentError for non-positive duration', () {
      expect(() => ClickThrottler(duration: Duration.zero), throwsA(isA<ArgumentError>()));
      expect(() => ClickThrottler(duration: const Duration(milliseconds: -100)), throwsA(isA<ArgumentError>()));
    });

    test('Throttles rapid synchronous clicks', () {
      final throttler = ClickThrottler(duration: const Duration(milliseconds: 100));
      int callCount = 0;

      throttler.run(() => callCount++);
      throttler.run(() => callCount++);
      throttler.run(() => callCount++);

      expect(callCount, equals(1));
      expect(throttler.isProcessing, isTrue);

      throttler.reset();
      expect(throttler.isProcessing, isFalse);
    });

    test('run rethrows exception and resets processing state after cooldown', () async {
      final throttler = ClickThrottler(duration: const Duration(milliseconds: 50));

      expect(
        () => throttler.run(() => throw FormatException('Sync error')),
        throwsA(isA<FormatException>()),
      );
      expect(throttler.isProcessing, isTrue);

      await Future.delayed(const Duration(milliseconds: 60));
      expect(throttler.isProcessing, isFalse);
    });

    test('runAsync executes and rethrows properly on failure', () async {
      final throttler = ClickThrottler(duration: const Duration(milliseconds: 50));

      await expectLater(
        () => throttler.runAsync(() async => throw StateError('Async error')),
        throwsA(isA<StateError>()),
      );
      expect(throttler.isProcessing, isTrue);

      await Future.delayed(const Duration(milliseconds: 60));
      expect(throttler.isProcessing, isFalse);
    });
  });

  group('ResponsiveUtils tests', () {
    testWidgets('Handles default widget context safely without throwing', (tester) async {
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            // Default tester surface width is 800.0, falling within tablet range
            expect(ResponsiveUtils.isDesktop(context), isFalse);
            expect(ResponsiveUtils.isTablet(context), isTrue);
            expect(ResponsiveUtils.isPhone(context), isFalse);
            return const SizedBox.shrink();
          },
        ),
      );
    });

    testWidgets('Correctly identifies phone, tablet, and desktop breakpoints', (tester) async {
      // Phone
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveUtils.isPhone(context), isTrue);
              expect(ResponsiveUtils.isTablet(context), isFalse);
              expect(ResponsiveUtils.isDesktop(context), isFalse);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      // Tablet
      tester.view.physicalSize = const Size(700, 1000);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveUtils.isPhone(context), isFalse);
              expect(ResponsiveUtils.isTablet(context), isTrue);
              expect(ResponsiveUtils.isDesktop(context), isFalse);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      // Desktop
      tester.view.physicalSize = const Size(1200, 900);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(ResponsiveUtils.isPhone(context), isFalse);
              expect(ResponsiveUtils.isTablet(context), isFalse);
              expect(ResponsiveUtils.isDesktop(context), isTrue);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
    });
  });

  group('RestartWidget tests', () {
    testWidgets('Rebuilds subtree with fresh key on restart', (tester) async {
      int buildCount = 0;

      await tester.pumpWidget(
        RestartWidget(
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                buildCount++;
                return Scaffold(
                  body: ElevatedButton(
                    onPressed: () => RestartWidget.restartApp(context),
                    child: const Text('Restart'),
                  ),
                );
              },
            ),
          ),
        ),
      );

      expect(buildCount, equals(1));
      await tester.tap(find.text('Restart'));
      await tester.pumpAndSettle();
      expect(buildCount, equals(2));
    });

    testWidgets('Calling restartApp with no RestartWidget ancestor logs warning safely', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              expect(() => RestartWidget.restartApp(context), returnsNormally);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
    });
  });

  group('AppKeyboardShortcuts tests', () {
    test('handlePageKey safely handles unhandled key event without throwing', () {
      final keyEvent = KeyDownEvent(
        physicalKey: PhysicalKeyboardKey.keyA,
        logicalKey: LogicalKeyboardKey.keyA,
        timeStamp: Duration.zero,
      );

      expect(() => AppKeyboardShortcuts.handlePageKey(keyEvent), returnsNormally);
    });
  });

  group('AppLogger tests', () {
    test('AppLogger log methods do not throw', () {
      expect(() => AppLogger.debug('Debug test', tag: 'Test'), returnsNormally);
      expect(() => AppLogger.info('Info test', tag: 'Test'), returnsNormally);
      expect(() => AppLogger.warning('Warn test', tag: 'Test', error: 'Sample error'), returnsNormally);
      expect(
        () => AppLogger.error(
          'Error test',
          tag: 'Test',
          error: Exception('Test exception'),
          stackTrace: StackTrace.current,
        ),
        returnsNormally,
      );
    });
  });
}
