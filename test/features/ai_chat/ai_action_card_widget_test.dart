import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/ai_chat/domain/entities/ai_action_entity.dart';
import 'package:habit_tracker/features/ai_chat/presentation/widgets/ai_action_card.dart';
import 'package:habit_tracker/generated/l10n.dart';

Widget createTestWidget({
  required AiActionEntity action,
  VoidCallback? onUndo,
  VoidCallback? onViewInHome,
}) {
  return MaterialApp(
    localizationsDelegates: const [
      S.delegate,
    ],
    supportedLocales: const [Locale('en')],
    home: Scaffold(
      body: Center(
        child: AiActionCard(
          action: action,
          onUndo: onUndo,
          onViewInHome: onViewInHome,
        ),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await S.load(const Locale('en'));
  });

  group('AiActionCard Widget Tests', () {
    testWidgets('Renders compact completeHabit card with habit name and icon buttons',
        (tester) async {
      bool undoPressed = false;
      bool viewInHomePressed = false;

      final action = AiActionEntity(
        id: 'act-1',
        type: AiActionType.completeHabit,
        title: 'Completed Habit',
        habitName: 'Drink Water',
        status: AiActionStatus.completed,
        timestamp: DateTime(2026, 1, 1, 9, 18),
        payload: {'habitName': 'Drink Water', 'previousCompleted': false},
      );

      await tester.pumpWidget(
        createTestWidget(
          action: action,
          onUndo: () => undoPressed = true,
          onViewInHome: () => viewInHomePressed = true,
        ),
      );

      await tester.pumpAndSettle();

      // Verify habit name, status pill, and compact subtitle are present
      expect(find.text('Drink Water'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      expect(find.text('Completed · 9:18 AM'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);

      // Verify Undo icon button works
      final undoBtn = find.byIcon(Icons.undo_rounded);
      expect(undoBtn, findsOneWidget);
      await tester.tap(undoBtn);
      expect(undoPressed, isTrue);

      // Verify View in Home icon button works
      final viewBtn = find.byIcon(Icons.open_in_new_rounded);
      expect(viewBtn, findsOneWidget);
      await tester.tap(viewBtn);
      expect(viewInHomePressed, isTrue);
    });

    testWidgets('Renders compact createRoutine card with count badge and habits line',
        (tester) async {
      final action = AiActionEntity(
        id: 'act-2',
        type: AiActionType.createRoutine,
        title: 'Morning Routine',
        habitNames: const ['Meditation', 'Reading', 'Pushups'],
        status: AiActionStatus.completed,
        timestamp: DateTime(2026, 1, 1, 8, 0),
        payload: {
          'routineName': 'Morning Miracle',
          'habitNames': ['Meditation', 'Reading', 'Pushups'],
        },
      );

      await tester.pumpWidget(createTestWidget(action: action));
      await tester.pumpAndSettle();

      expect(find.text('Morning Miracle'), findsOneWidget);
      expect(find.text('3 habits'), findsOneWidget);
      expect(find.text('Meditation · Reading · Pushups'), findsOneWidget);
      expect(find.byIcon(Icons.playlist_add_check_rounded), findsOneWidget);
    });

    testWidgets('Renders compact scheduleReminder card with time badge',
        (tester) async {
      final action = AiActionEntity(
        id: 'act-3',
        type: AiActionType.scheduleReminder,
        title: 'Reminder Scheduled',
        habitName: 'Evening Reading',
        status: AiActionStatus.completed,
        timestamp: DateTime(2026, 1, 1, 10, 5),
        payload: {
          'habitName': 'Evening Reading',
          'time': '21:30',
        },
      );

      await tester.pumpWidget(createTestWidget(action: action));
      await tester.pumpAndSettle();

      expect(find.text('Evening Reading'), findsOneWidget);
      expect(find.text('21:30'), findsOneWidget);
      expect(find.byIcon(Icons.alarm_rounded), findsOneWidget);
    });

    testWidgets('Renders compact updateHabit card with new and old names',
        (tester) async {
      final action = AiActionEntity(
        id: 'act-4',
        type: AiActionType.updateHabit,
        title: 'Habit Updated',
        habitName: 'New Polished Name',
        status: AiActionStatus.completed,
        timestamp: DateTime(2026, 1, 1, 14, 30),
        payload: {
          'oldName': 'Old Habit Name',
          'newName': 'New Polished Name',
        },
      );

      await tester.pumpWidget(createTestWidget(action: action));
      await tester.pumpAndSettle();

      expect(find.text('New Polished Name'), findsOneWidget);
      expect(find.text('Old Habit Name · 2:30 PM'), findsOneWidget);
      expect(find.byIcon(Icons.edit_rounded), findsOneWidget);
    });

    testWidgets('Renders compact deleteHabit card with habit name',
        (tester) async {
      final action = AiActionEntity(
        id: 'act-5',
        type: AiActionType.deleteHabit,
        title: 'Habit Deleted',
        habitName: 'Discarded Routine',
        status: AiActionStatus.completed,
        timestamp: DateTime(2026, 1, 1, 11, 0),
        payload: {
          'habitName': 'Discarded Routine',
        },
      );

      await tester.pumpWidget(createTestWidget(action: action));
      await tester.pumpAndSettle();

      expect(find.text('Discarded Routine'), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
    });

    testWidgets('Renders incomplete habit card with replay icon and incomplete badge',
        (tester) async {
      final action = AiActionEntity(
        id: 'act-6',
        type: AiActionType.completeHabit,
        title: 'Incomplete',
        habitName: 'Missed Habit',
        status: AiActionStatus.completed,
        timestamp: DateTime(2026, 1, 1, 12, 0),
        payload: {
          'habitName': 'Missed Habit',
          'isCompleted': false,
        },
      );

      await tester.pumpWidget(createTestWidget(action: action));
      await tester.pumpAndSettle();

      expect(find.text('Missed Habit'), findsOneWidget);
      expect(find.text(S.current.incomplete), findsOneWidget);
      expect(find.text(S.current.aiActionCelebrationTitle), findsNothing);
      expect(find.byIcon(Icons.auto_awesome), findsNothing);
      expect(find.byIcon(Icons.replay_rounded), findsOneWidget);
    });

    test('Arabic localization strings match expected translations', () async {
      await S.load(const Locale('ar'));

      expect(S.current.aiActionCelebrationTitle, 'إنجاز رائع! خطوة جديدة نحو هويتك 🔥');
      expect(S.current.aiActionUndo, 'تراجع');
      expect(S.current.aiActionUndone, 'تم التراجع');
      expect(S.current.aiActionViewInHome, 'عرض في الرئيسية');
      expect(S.current.aiActionHabitCompleted, 'تم إنجاز العادة بنجاح!');
      expect(S.current.aiActionHabitCreated, 'تمت إضافة العادة');
      expect(S.current.aiActionRoutineCreated, 'تم إنشاء الروتين بنجاح');
      expect(S.current.aiActionHabitUpdated, 'تم تعديل العادة');
      expect(S.current.aiActionHabitDeleted, 'تم حذف العادة');
      expect(S.current.aiActionReminderScheduled, 'تم ضبط التذكير اليومي');
      expect(S.current.aiActionPerformanceAnalyzed, 'تم تحليل الأداء السلوكي');
    });
  });
}
