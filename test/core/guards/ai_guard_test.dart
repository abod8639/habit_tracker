import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/components/app_confirmation_dialog.dart';
import 'package:habit_tracker/core/guards/ai_guard.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    AiGuard.resetForTesting();
  });

  Widget createTestApp(Widget child) {
    return MaterialApp(
      localizationsDelegates: const [
        S.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      home: Scaffold(body: child),
    );
  }

  group('AiGuard Error Handling & Protection', () {
    testWidgets('executes onValid when healthCheck succeeds', (tester) async {
      AiGuard.registerHealthCheckHandler(() async => true);
      var called = false;

      await tester.pumpWidget(
        createTestApp(
          Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () => AiGuard.protect(
                  context,
                  onValid: () => called = true,
                ),
                child: const Text('Open AI'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open AI'));
      await tester.pumpAndSettle();

      expect(called, isTrue);
    });

    testWidgets('gracefully degrades and prevents navigation when healthCheck throws', (tester) async {
      AiGuard.registerHealthCheckHandler(() async => throw StateError('Network timeout'));
      var called = false;

      await tester.pumpWidget(
        createTestApp(
          Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () => AiGuard.protect(
                  context,
                  onValid: () => called = true,
                ),
                child: const Text('Open AI'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open AI'));
      await tester.pumpAndSettle();

      // onValid should NOT have been called
      expect(called, isFalse);
    });

    testWidgets('safely catches error when configHandler throws', (tester) async {
      AiGuard.registerHealthCheckHandler(() async => false);
      AiGuard.registerConfigHandler((context) async => throw Exception('Config route crashed'));

      await tester.pumpWidget(
        createTestApp(
          Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () => AiGuard.protect(
                  context,
                  onValid: () {},
                ),
                child: const Text('Open AI'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open AI'));
      await tester.pumpAndSettle();

      // Dialog should be displayed
      expect(find.byType(AppConfirmationDialog), findsOneWidget);

      // Tap confirm button inside dialog (configureApiKey)
      final confirmBtn = find.text(S.current.configureApiKey);
      if (confirmBtn.evaluate().isNotEmpty) {
        await tester.tap(confirmBtn);
        // Should not throw unhandled exception
        await tester.pumpAndSettle();
      }
    });
  });
}
