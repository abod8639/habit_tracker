import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/core/database/widgets/database_error_card.dart';
import 'package:habit_tracker/core/error/failures.dart';
import '../error/error_test_helpers.dart';

class FailingDatabase extends AppDatabase {
  FailingDatabase() : super(NativeDatabase.memory());

  @override
  Future<bool> ping() async => false;
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('DatabaseStatusNotifier tests', () {
    test('Initializes with healthy state for open DB', () async {
      final container = createTestContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
        ],
      );

      final state = await container.read(databaseStatusProvider.future);
      expect(state, isTrue);
    });

    test('Health check captures failure and preserves typed Failure in AsyncError', () async {
      final failingDb = FailingDatabase();
      final container = createTestContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(failingDb),
        ],
      );

      final result = await container
          .read(databaseStatusProvider.notifier)
          .checkHealth();

      expect(result, isLeftFailure<CacheFailure>());

      final asyncState = container.read(databaseStatusProvider);
      expect(asyncState, isA<AsyncError>());
      expect(asyncState.error, isA<CacheFailure>());
      expect((asyncState.error as CacheFailure).message, contains('Database health check failed'));
      await failingDb.close();
    });
  });

  group('DatabaseErrorCard widget tests', () {
    testWidgets('Renders child when database is healthy', (tester) async {
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: DatabaseErrorCard(
                child: Text('App Content Working'),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('App Content Working'), findsOneWidget);
    });

    testWidgets('Renders error UI when database status is AsyncError', (tester) async {
      final failingDb = FailingDatabase();
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(failingDb),
        ],
      );
      addTearDown(container.dispose);

      await container.read(databaseStatusProvider.notifier).checkHealth();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: DatabaseErrorCard(
                child: Text('Hidden Content'),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Database Error'), findsOneWidget);
      expect(find.text('Retry Connection'), findsOneWidget);
      expect(find.text('Hidden Content'), findsNothing);
      await failingDb.close();
    });
  });
}
