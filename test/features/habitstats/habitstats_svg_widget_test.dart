import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/components/neumorphic_empty_state.dart';
import 'package:habit_tracker/core/components/neumorphic_icon_button.dart';
import 'package:habit_tracker/features/habitstats/domain/entities/habit_stats_entity.dart';
import 'package:habit_tracker/features/habitstats/presentation/providers/habitstats_providers.dart';
import 'package:habit_tracker/features/habitstats/presentation/widget/build_bar_chart.dart';
import 'package:habit_tracker/features/habitstats/presentation/widget/build_habit_list.dart';
import 'package:habit_tracker/features/habitstats/presentation/widget/build_habit_list_card.dart';
import 'package:habit_tracker/features/habitstats/presentation/widget/build_pie_chart.dart';
import 'package:habit_tracker/features/habitstats/presentation/widget/build_streak_badge.dart';
import 'package:habit_tracker/features/habitstats/presentation/widget/build_summary_card.dart';
import 'package:habit_tracker/features/habitstats/presentation/widget/build_total_habits_stat_card.dart';
import 'package:habit_tracker/features/habitstats/presentation/widget/build_trend_chart.dart';
import 'package:habit_tracker/features/home/domain/entities/habit_entity.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';

class _FakeHabitStatsNotifier extends HabitStatsNotifier {
  final HabitStatsState _initial;

  _FakeHabitStatsNotifier(this._initial);

  @override
  Future<HabitStatsState> build() async => _initial;
}

Widget _wrapWithProviders(
  Widget child, {
  HabitStatsState? state,
}) {
  final app = MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: const [
      S.delegate,
      DefaultMaterialLocalizations.delegate,
      DefaultWidgetsLocalizations.delegate,
    ],
    supportedLocales: S.delegate.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  if (state == null) return app;
  return ProviderScope(
    overrides: [
      habitStatsNotifierProvider.overrideWith(
        () => _FakeHabitStatsNotifier(state),
      ),
    ],
    child: app,
  );
}

void main() {
  setUpAll(() async {
    await S.load(const Locale('en'));
  });

  testWidgets('SummaryCard and StreakBadge render SVGs without Material Icons',
      (tester) async {
    const state = HabitStatsState(
      stats: HabitStatsEntity(
        totalHabits: 5,
        completedHabits: 3,
        streak: 12,
        completionRate: 0.6,
      ),
    );

    await tester.pumpWidget(
      _wrapWithProviders(
        const Column(
          children: [
            SummaryCard(),
            StreakBadge(streak: 12),
            StreakBadge(streak: 0),
          ],
        ),
        state: state,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TotalHabitsStatCard), findsOneWidget);
    expect(find.byType(CompletionPieChartCard), findsOneWidget);
    expect(find.byType(StreakStatCard), findsOneWidget);
    // SummaryCard renders 2 SVGs (total + flame) + 2 StreakBadges = 4 SvgPictures
    expect(find.byType(SvgPicture), findsNWidgets(4));
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('Empty states render SVGs without Material Icons',
      (tester) async {
    const emptyState = HabitStatsState(
      todaySummary: [],
      overallTrend: [],
      individualTrends: {},
    );

    await tester.pumpWidget(
      _wrapWithProviders(
        const Column(
          children: [
            TodayBarChartCard(),
            CompletionPieChartCard(),
            TrendChartCard(),
            HabitListCard(),
          ],
        ),
        state: emptyState,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NeumorphicEmptyState), findsNWidgets(4));
    expect(find.byType(SvgPicture), findsNWidgets(4));
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets(
      'HabitListCard and HabitSubList render SVG status indicators without Material Icons',
      (tester) async {
    final populatedState = HabitStatsState(
      todaySummary: [
        HabitEntity(
          id: '1',
          name: 'Drink Water',
          isCompleted: true,
          createdAt: DateTime(2026, 1, 1),
        ),
        HabitEntity(
          id: '2',
          name: 'Read 20 pages',
          isCompleted: false,
          createdAt: DateTime(2026, 1, 1),
        ),
      ],
    );

    await tester.pumpWidget(
      _wrapWithProviders(
        const HabitListCard(),
        state: populatedState,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HabitSubList), findsNWidgets(2));
    // 2 section header circles + 2 habit status indicators = 4 SVGs
    expect(find.byType(SvgPicture), findsNWidgets(4));
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('NeumorphicIconButton supports svgPath and triggers onPressed',
      (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      _wrapWithProviders(
        NeumorphicIconButton(
          svgPath: 'assets/svg/habitstats/stat_stacked_chart.svg',
          tooltip: 'Toggle',
          onPressed: () => tapped = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SvgPicture), findsOneWidget);
    expect(find.byType(Icon), findsNothing);

    await tester.tap(find.byType(NeumorphicIconButton));
    expect(tapped, isTrue);
  });
}
