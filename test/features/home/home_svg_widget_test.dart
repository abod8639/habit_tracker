import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/home/presentation/providers/habit_providers.dart';
import 'package:habit_tracker/features/home/presentation/providers/habit_state.dart';
import 'package:habit_tracker/features/home/presentation/widget/drawer_menu_button.dart';
import 'package:habit_tracker/features/home/presentation/widget/habit_confirmation_dialog.dart';
import 'package:habit_tracker/features/home/presentation/widget/home_app_bar.dart';
import 'package:habit_tracker/features/home/presentation/widget/my_fab.dart';
import 'package:habit_tracker/features/home/presentation/widget/my_text_taile.dart';
import 'package:habit_tracker/features/home/presentation/widget/neumorphic_color_picker_dialog.dart';
import 'package:habit_tracker/features/home/presentation/widget/no_habits_yet.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';

class _FakeHabitNotifier extends HabitNotifier {
  @override
  HabitState build() => const HabitState();
}

Widget _wrapWithApp(Widget child) {
  return ProviderScope(
    overrides: [
      habitNotifierProvider.overrideWith(_FakeHabitNotifier.new),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        S.delegate,
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  setUpAll(() async {
    await S.load(const Locale('en'));
  });

  testWidgets('Home widgets render SVG graphics without Material Icons',
      (tester) async {
    await tester.pumpWidget(
      _wrapWithApp(
        CustomScrollView(
          slivers: [
            const HomeAppBar(),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const DrawerMenuButton(),
                  const MyfloatingActionButton(),
                  const NoHabitsYet(),
                  MyTextTaile(
                    habitId: 'h1',
                    habitName: 'Morning Walk',
                    habitCompleted: true,
                    onChanged: (_) {},
                    onDelete: (_) {},
                    onEdit: (_) {},
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    // HomeAppBar (2: menu + trophy) + DrawerMenuButton (1) + MyfloatingActionButton (1)
    // + NoHabitsYet (1) + MyTextTaile checked box (1) = 6 SvgPictures
    expect(find.byType(SvgPicture), findsNWidgets(6));
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets(
      'Home dialogs render SVG icons without Material Icons', (tester) async {
    await tester.pumpWidget(
      _wrapWithApp(
        const SingleChildScrollView(
          child: Column(
            children: [
              NeumorphicColorPickerDialog(),
              HabitConfirmationDialog(extractedHabits: ['Read 10 pages']),
              HabitConfirmationDialog(extractedHabits: []),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SvgPicture), findsWidgets);
    expect(find.byType(Icon), findsNothing);
  });
}
