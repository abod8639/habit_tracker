import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/components/build_error_screen.dart';
import 'package:habit_tracker/core/components/invalid_time_screen.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/time_guard_wrapper.dart';
import 'package:habit_tracker/core/providers/time_validation_provider.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrapWithLocalization(Widget child) {
  return MaterialApp(
    localizationsDelegates: const [
      S.delegate,
      GlobalWidgetsLocalizations.delegate,
    ],
    supportedLocales: S.delegate.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ErrorView Component Error Handling', () {
    testWidgets('renders title, error message, and triggers onRetry', (tester) async {
      var retried = false;

      await tester.pumpWidget(
        _wrapWithLocalization(
          ErrorView(
            title: 'Test Error Title',
            errorMessage: 'Network connection lost',
            onRetry: () => retried = true,
          ),
        ),
      );

      expect(find.text('Test Error Title'), findsOneWidget);
      expect(find.text('Network connection lost'), findsOneWidget);

      final retryBtn = find.byType(NeumorphicButton);
      expect(retryBtn, findsOneWidget);

      await tester.tap(retryBtn);
      await tester.pump();

      expect(retried, isTrue);
    });

    testWidgets('renders cleanly without card container when asCard is false', (tester) async {
      await tester.pumpWidget(
        _wrapWithLocalization(
          const ErrorView(
            title: 'Simple Error',
            asCard: false,
          ),
        ),
      );

      expect(find.text('Simple Error'), findsOneWidget);
    });

    testWidgets('buildErrorScreen builds valid ErrorView', (tester) async {
      final widget = buildErrorScreen(errorMessage: 'Legacy error call');
      await tester.pumpWidget(_wrapWithLocalization(widget));

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Legacy error call'), findsOneWidget);
    });
  });

  group('TimeGuardWrapper & InvalidTimeScreen Guard', () {
    testWidgets('displays normal child when time is valid (untampered)', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: _wrapWithLocalization(
            const TimeGuardWrapper(
              child: Text('Protected Main Content'),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.text('Protected Main Content'), findsOneWidget);
      expect(find.byType(InvalidTimeScreen), findsNothing);
    });

    testWidgets('displays InvalidTimeScreen when isTampered is true', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            timeValidationNotifierProvider.overrideWith(
              () => _TamperedTimeValidationNotifier(),
            ),
          ],
          child: _wrapWithLocalization(
            const TimeGuardWrapper(
              child: Text('Protected Main Content'),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(InvalidTimeScreen), findsOneWidget);
      expect(find.text('Protected Main Content'), findsNothing);
    });
  });
}

class _TamperedTimeValidationNotifier extends TimeValidationNotifier {
  @override
  TimeValidationState build() {
    return TimeValidationState(
      isValidating: false,
      isTampered: true,
      reason: 'Clock skew detected',
      deviceTime: DateTime(2020, 1, 1),
    );
  }
}
