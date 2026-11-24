import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/ai_chat/domain/entities/ai_action_entity.dart';
import 'package:habit_tracker/features/ai_chat/presentation/widgets/ai_action_card.dart';
import 'package:habit_tracker/generated/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await S.load(const Locale('en'));
  });

  Widget createTestWidget(Widget child) {
    return MaterialApp(
      localizationsDelegates: const [
        S.delegate,
      ],
      supportedLocales: const [Locale('en')],
      home: Scaffold(
        body: child,
      ),
    );
  }

  group('AiActionCard Widget Tests', () {
    testWidgets('renders completed state with Undo and View in Home buttons',
        (tester) async {
      bool undoCalled = false;
      bool viewInHomeCalled = false;

      final action = AiActionEntity(
        id: 'test_1',
        type: AiActionType.createHabit,
        title: 'Habit Added',
        habitName: 'Reading Books',
        status: AiActionStatus.completed,
        timestamp: DateTime(2026, 1, 1, 9, 15),
      );

      await tester.pumpWidget(
        createTestWidget(
          AiActionCard(
            action: action,
            onUndo: () => undoCalled = true,
            onViewInHome: () => viewInHomeCalled = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Reading Books'), findsOneWidget);
      expect(find.text('New'), findsOneWidget);
      expect(find.text('Habit Added · 9:15 AM'), findsOneWidget);

      final undoButton = find.byIcon(Icons.undo_rounded);
      expect(undoButton, findsOneWidget);
      await tester.tap(undoButton);
      expect(undoCalled, isTrue);

      final viewButton = find.byIcon(Icons.open_in_new_rounded);
      expect(viewButton, findsOneWidget);
      await tester.tap(viewButton);
      expect(viewInHomeCalled, isTrue);
    });

    testWidgets('renders failed state with error style, message, and Retry button',
        (tester) async {
      bool retryCalled = false;

      final action = AiActionEntity(
        id: 'test_failed_1',
        type: AiActionType.completeHabit,
        title: 'Habit not found',
        habitName: 'Swimming',
        status: AiActionStatus.failed,
        payload: {'error': 'No habit found matching "Swimming"'},
        timestamp: DateTime.now(),
      );

      await tester.pumpWidget(
        createTestWidget(
          AiActionCard(
            action: action,
            onRetry: () => retryCalled = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Swimming'), findsOneWidget);
      expect(find.text('Habit not found'), findsOneWidget);
      expect(find.text('No habit found matching "Swimming"'), findsOneWidget);

      // Verify Undo button is NOT shown for failed actions
      expect(find.byIcon(Icons.undo_rounded), findsNothing);

      // Verify Retry button is shown and clickable
      final retryButton = find.byIcon(Icons.refresh_rounded);
      expect(retryButton, findsOneWidget);
      await tester.tap(retryButton);
      expect(retryCalled, isTrue);
    });

    testWidgets('renders undone state correctly without trailing Undo button',
        (tester) async {
      final action = AiActionEntity(
        id: 'test_undone_1',
        type: AiActionType.createHabit,
        title: 'Habit Added',
        habitName: 'Morning Run',
        status: AiActionStatus.undone,
        timestamp: DateTime(2026, 1, 1, 10, 0),
      );

      await tester.pumpWidget(
        createTestWidget(
          AiActionCard(
            action: action,
            onUndo: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Morning Run'), findsOneWidget);
      expect(find.text('Undone'), findsOneWidget);
      // Leading icon is Icons.undo_rounded, but no trailing Undo button
      expect(find.byIcon(Icons.undo_rounded), findsOneWidget);
    });
  });
}
