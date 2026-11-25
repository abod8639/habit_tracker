import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/home/presentation/widget/curved_bottom_nav_bar.dart';
import 'package:habit_tracker/generated/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget createWidgetUnderTest({required VoidCallback onAddHabit}) {
    return MaterialApp(
      localizationsDelegates: const [
        S.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      home: Scaffold(
        bottomNavigationBar: CurvedBottomNavBar(
          onAddHabit: onAddHabit,
        ),
      ),
    );
  }

  testWidgets(
    'CurvedBottomNavBar renders 3 items: Stats, Add Habit FAB, AI Coach',
    (WidgetTester tester) async {
      bool addHabitCalled = false;

      await tester.pumpWidget(
        createWidgetUnderTest(
          onAddHabit: () {
            addHabitCalled = true;
          },
        ),
      );
      await tester.pumpAndSettle();

      // Verify Stats, Add FAB, and AI Coach all render SVG icons cleanly
      expect(find.byType(SvgPicture), findsNWidgets(3));
      expect(find.byIcon(Icons.auto_graph_sharp), findsNothing);
      expect(find.byIcon(Icons.add_rounded), findsNothing);
      expect(find.byIcon(Icons.psychology), findsNothing);

      // Tap Center Add FAB (has home_add.svg inside Tooltip or center GestureDetector)
      final addButtonFinder = find.byTooltip(S.current.addNewHabit);
      expect(addButtonFinder, findsOneWidget);
      await tester.tap(addButtonFinder);
      await tester.pumpAndSettle();
      expect(addHabitCalled, isTrue);
    },
  );
}
