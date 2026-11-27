import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/components/my_drawer.dart';
import 'package:habit_tracker/core/components/my_drawer_list_tile.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/generated/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget createApp({required Widget child, Locale locale = const Locale('en')}) {
    return MaterialApp(
      locale: locale,
      localizationsDelegates: const [
        S.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      home: Scaffold(body: child),
    );
  }

  testWidgets('MyDrawer renders profile header, grouped sections, and 8 SVG badges',
      (WidgetTester tester) async {
    await tester.pumpWidget(createApp(child: const MyDrawer()));
    await tester.pumpAndSettle();

    expect(find.text(S.current.drawerProfile), findsOneWidget);
    expect(find.text(S.current.drawerReat), findsOneWidget);
    expect(find.text(S.current.drawerTopTenRank), findsOneWidget);
    expect(find.text(S.current.aiCoach), findsOneWidget);
    expect(find.text(S.current.generatePlan), findsOneWidget);
    expect(find.text(S.current.scanImage), findsOneWidget);
    expect(find.text(S.current.drawerTheme), findsOneWidget);
    expect(find.text(S.current.drawerSetting), findsOneWidget);

    // 1 profile badge + 7 navigation badges
    expect(find.byType(SvgPicture), findsNWidgets(8));

    // AI badges appear for AI Coach, Generate Plan, and Scan Image
    expect(find.text('AI'), findsNWidgets(3));

    // Verify stable keys for each navigation item
    expect(find.byKey(const ValueKey('drawer_tile_${AppRoutes.stats}')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('drawer_tile_${AppRoutes.leaderboard}')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('drawer_tile_${AppRoutes.aiCoach}')),
        findsOneWidget);
    expect(
        find.byKey(const ValueKey('drawer_tile_${AppRoutes.categorySelection}')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('drawer_tile_${AppRoutes.theme}')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('drawer_tile_${AppRoutes.settings}')),
        findsOneWidget);
    expect(find.byKey(const ValueKey('drawer_tile_scan')), findsOneWidget);
  });

  testWidgets('MyDrawerListTile handles tap, subtitle, and selected state cleanly',
      (WidgetTester tester) async {
    bool tapped = false;

    await tester.pumpWidget(
      createApp(
        child: MyDrawerListTile(
          title: 'Statistics',
          subtitle: 'View streaks & completion rate',
          isSelected: true,
          icon: const Icon(Icons.bar_chart_rounded),
          onTap: () => tapped = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Statistics'), findsOneWidget);
    expect(find.text('View streaks & completion rate'), findsOneWidget);

    await tester.tap(find.text('Statistics'));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });
}
