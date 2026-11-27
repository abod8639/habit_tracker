import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/home/presentation/widget/curved_bottom_nav_bar.dart';
import 'package:habit_tracker/generated/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget createWidgetUnderTest({
    required VoidCallback onAddHabit,
    VoidCallback? onScanImage,
    VoidCallback? onGeneratePlan,
  }) {
    return MaterialApp(
      localizationsDelegates: const [
        S.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      home: Scaffold(
        bottomNavigationBar: CurvedBottomNavBar(
          onAddHabit: onAddHabit,
          onScanImage: onScanImage,
          onGeneratePlan: onGeneratePlan,
        ),
      ),
    );
  }

  testWidgets(
    'CurvedBottomNavBar renders 5 items and opens 3-option FAB menu (Scan left, Manual center, Plan right)',
    (WidgetTester tester) async {
      bool addHabitCalled = false;
      bool scanImageCalled = false;
      bool generatePlanCalled = false;

      await tester.pumpWidget(
        createWidgetUnderTest(
          onAddHabit: () => addHabitCalled = true,
          onScanImage: () => scanImageCalled = true,
          onGeneratePlan: () => generatePlanCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      // Verify Stats, Leaderboard, Add FAB, AI Coach, and Settings render SVG icons cleanly
      expect(find.byType(SvgPicture), findsNWidgets(5));
      expect(find.byTooltip(S.current.drawerReat), findsOneWidget);
      expect(find.byTooltip(S.current.drawerTopTenRank), findsOneWidget);
      expect(find.byTooltip(S.current.aiCoach), findsOneWidget);
      expect(find.byTooltip(S.current.drawerSetting), findsOneWidget);
      expect(find.byIcon(Icons.auto_graph_sharp), findsNothing);
      expect(find.byIcon(Icons.add_rounded), findsNothing);
      expect(find.byIcon(Icons.psychology), findsNothing);

      // Tap Center Add FAB -> expands 3 options without firing onAddHabit yet
      final addButtonFinder = find.byTooltip(S.current.addNewHabit);
      expect(addButtonFinder, findsOneWidget);
      await tester.tap(addButtonFinder);
      await tester.pumpAndSettle();
      expect(addHabitCalled, isFalse);

      final scanOption = find.byKey(const ValueKey('fab_option_scan'));
      final manualOption = find.byKey(const ValueKey('fab_option_manual'));
      final planOption = find.byKey(const ValueKey('fab_option_plan'));

      expect(scanOption, findsOneWidget);
      expect(manualOption, findsOneWidget);
      expect(planOption, findsOneWidget);
      expect(find.byType(SvgPicture), findsNWidgets(8));

      // Verify spatial ordering: Left (Scan) < Center (Manual, elevated) < Right (Plan)
      final scanCenter = tester.getCenter(scanOption);
      final manualCenter = tester.getCenter(manualOption);
      final planCenter = tester.getCenter(planOption);
      expect(scanCenter.dx, lessThan(manualCenter.dx));
      expect(manualCenter.dx, lessThan(planCenter.dx));
      expect(manualCenter.dy, lessThan(scanCenter.dy));

      // Tap Center (Manual) -> invokes onAddHabit and dismisses menu
      await tester.tap(manualOption);
      await tester.pumpAndSettle();
      expect(addHabitCalled, isTrue);
      expect(manualOption, findsNothing);

      // Re-open and tap Left (Scan Image)
      await tester.tap(find.byTooltip(S.current.addNewHabit));
      await tester.pumpAndSettle();
      await tester.tap(scanOption);
      await tester.pumpAndSettle();
      expect(scanImageCalled, isTrue);
      expect(scanOption, findsNothing);

      // Re-open and tap Right (Plan / Category Selection)
      await tester.tap(find.byTooltip(S.current.addNewHabit));
      await tester.pumpAndSettle();
      await tester.tap(planOption);
      await tester.pumpAndSettle();
      expect(generatePlanCalled, isTrue);
      expect(planOption, findsNothing);

      // Re-open and tap outside to dismiss without firing callbacks
      addHabitCalled = false;
      scanImageCalled = false;
      generatePlanCalled = false;
      await tester.tap(find.byTooltip(S.current.addNewHabit));
      await tester.pumpAndSettle();
      expect(manualOption, findsOneWidget);
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(manualOption, findsNothing);
      expect(addHabitCalled, isFalse);
      expect(scanImageCalled, isFalse);
      expect(generatePlanCalled, isFalse);
    },
  );
}
