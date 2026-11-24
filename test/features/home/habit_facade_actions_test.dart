import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/core/events/app_event_bus.dart';
import 'package:habit_tracker/core/services/firestore_service.dart';
import 'package:habit_tracker/features/home/data/datasources/habit_sql_local_data_source.dart';
import 'package:habit_tracker/features/home/data/facade/habit_facade_impl.dart';
import 'package:habit_tracker/features/home/data/repositories/habit_repository_impl.dart';
import 'package:habit_tracker/features/home/presentation/providers/habit_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late ProviderContainer container;
  late HabitFacadeImpl facade;
  late AppEventBus eventBus;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final sqlLocalDataSource = HabitSqlLocalDataSource(db);
    await sqlLocalDataSource.init();

    final repo = HabitRepositoryImpl(
      localDataSource: sqlLocalDataSource,
      firestoreService: FirestoreService(),
    );

    eventBus = AppEventBus();

    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        habitLocalDataSourceProvider.overrideWithValue(sqlLocalDataSource),
        habitRepositoryProvider.overrideWithValue(repo),
        appEventBusProvider.overrideWithValue(eventBus),
      ],
    );

    // Initialize HabitNotifier
    await container.read(habitNotifierProvider.notifier).refreshData();
    facade = container.read(habitFacadeImplementationProvider) as HabitFacadeImpl;
  });

  tearDown(() async {
    eventBus.dispose();
    container.dispose();
    await db.close();
  });

  group('HabitFacadeImpl Agentic Action Methods Tests', () {
    test('addSingleHabit adds habit and fires HabitCreatedEvent', () async {
      AppEvent? capturedEvent;
      final sub = eventBus.on<HabitCreatedEvent>().listen((e) => capturedEvent = e);

      final success = await facade.addSingleHabit('Daily Coding');
      expect(success, isTrue);

      final existing = await facade.getExistingHabitNames();
      expect(existing, contains('Daily Coding'));

      await Future.delayed(const Duration(milliseconds: 50));
      expect(capturedEvent, isA<HabitCreatedEvent>());
      expect((capturedEvent as HabitCreatedEvent).habitName, 'Daily Coding');

      await sub.cancel();
    });

    test('addSingleHabit with empty string returns false', () async {
      final success = await facade.addSingleHabit('   ');
      expect(success, isFalse);
    });

    test('toggleHabitByName toggles status and fires HabitToggledEvent', () async {
      await facade.addSingleHabit('Morning Run');

      AppEvent? capturedEvent;
      final sub = eventBus.on<HabitToggledEvent>().listen((e) => capturedEvent = e);

      final toggleSuccess = await facade.toggleHabitByName('morning run', isCompleted: true);
      expect(toggleSuccess, isTrue);

      final summary = await facade.getHabitsSummary();
      final runHabit = summary.firstWhere((h) => h.name == 'Morning Run');
      expect(runHabit.isCompleted, isTrue);

      await Future.delayed(const Duration(milliseconds: 50));
      expect(capturedEvent, isA<HabitToggledEvent>());
      expect((capturedEvent as HabitToggledEvent).isCompleted, isTrue);

      // Invert toggle without explicit isCompleted
      await facade.toggleHabitByName('Morning Run');
      final updatedSummary = await facade.getHabitsSummary();
      final toggledHabit = updatedSummary.firstWhere((h) => h.name == 'Morning Run');
      expect(toggledHabit.isCompleted, isFalse);

      await sub.cancel();
    });

    test('editHabitByName updates name and fires HabitUpdatedEvent', () async {
      await facade.addSingleHabit('Old Title');

      AppEvent? capturedEvent;
      final sub = eventBus.on<HabitUpdatedEvent>().listen((e) => capturedEvent = e);

      final editSuccess = await facade.editHabitByName('Old Title', 'New Shiny Title');
      expect(editSuccess, isTrue);

      final existing = await facade.getExistingHabitNames();
      expect(existing, contains('New Shiny Title'));
      expect(existing, isNot(contains('Old Title')));

      await Future.delayed(const Duration(milliseconds: 50));
      expect(capturedEvent, isA<HabitUpdatedEvent>());
      expect((capturedEvent as HabitUpdatedEvent).newName, 'New Shiny Title');

      await sub.cancel();
    });

    test('deleteHabitByName removes habit and fires HabitDeletedEvent', () async {
      await facade.addSingleHabit('Habit To Remove');

      AppEvent? capturedEvent;
      final sub = eventBus.on<HabitDeletedEvent>().listen((e) => capturedEvent = e);

      final deleteSuccess = await facade.deleteHabitByName('habit to remove');
      expect(deleteSuccess, isTrue);

      final existing = await facade.getExistingHabitNames();
      expect(existing, isNot(contains('Habit To Remove')));

      await Future.delayed(const Duration(milliseconds: 50));
      expect(capturedEvent, isA<HabitDeletedEvent>());

      await sub.cancel();
    });

    test('deleteHabitByName on nonexistent habit returns false', () async {
      final deleteSuccess = await facade.deleteHabitByName('Nonexistent');
      expect(deleteSuccess, isFalse);
    });

    test('getHabitPerformanceAnalytics computes metrics accurately', () async {
      await facade.addSingleHabit('Habit A');
      await facade.addSingleHabit('Habit B');
      await facade.toggleHabitByName('Habit A', isCompleted: true);

      final analytics = await facade.getHabitPerformanceAnalytics(days: 14);
      expect(analytics['totalHabits'], 2);
      expect(analytics['completedToday'], 1);
      expect(analytics['completionRateToday'], 50);
      expect(analytics['evaluatedDays'], 14);
      expect(analytics['habits'], isA<List>());
      expect((analytics['habits'] as List).length, 2);
    });

    test('findHabitByName finds habit with exact and Arabic normalized queries', () async {
      await facade.addSingleHabit('أذكار الصباح');
      await facade.addSingleHabit('رياضة يومية');

      // 1. Exact match
      final exact = await facade.findHabitByName('أذكار الصباح');
      expect(exact, isNotNull);
      expect(exact!.name, 'أذكار الصباح');

      // 2. Normalized alef/hamza match ("اذكار" matches "أذكار")
      final hamzaMatch = await facade.findHabitByName('اذكار الصباح');
      expect(hamzaMatch, isNotNull);
      expect(hamzaMatch!.name, 'أذكار الصباح');

      // 3. Normalized taa-marbuta match ("رياضه" matches "رياضة")
      final taaMatch = await facade.findHabitByName('رياضه يوميه');
      expect(taaMatch, isNotNull);
      expect(taaMatch!.name, 'رياضة يومية');

      // 4. Definite article "ال" match ("الرياضة" matches "رياضة")
      final alMatch = await facade.findHabitByName('الرياضة');
      expect(alMatch, isNotNull);
      expect(alMatch!.name, 'رياضة يومية');

      // 5. Nonexistent habit returns null
      final nonexistent = await facade.findHabitByName('سباحة');
      expect(nonexistent, isNull);
    });
  });
}
