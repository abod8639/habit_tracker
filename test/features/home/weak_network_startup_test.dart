import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/providers/core_providers.dart';
import 'package:habit_tracker/core/services/firestore_service.dart';
import 'package:habit_tracker/core/storage/key_value_storage.dart';
import 'package:habit_tracker/features/auth/domain/entities/auth_entity.dart';
import 'package:habit_tracker/features/auth/domain/repositories/auth_repository.dart';
import 'package:habit_tracker/features/auth/presentation/providers/auth_providers.dart';
import 'package:habit_tracker/features/home/data/datasources/habit_sql_local_data_source.dart';
import 'package:habit_tracker/features/home/data/models/habit_model.dart';
import 'package:habit_tracker/features/home/data/repositories/habit_repository_impl.dart';
import 'package:habit_tracker/features/home/presentation/providers/habit_providers.dart';
import 'package:habit_tracker/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:habit_tracker/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:habit_tracker/features/profile/data/models/badge_model.dart';
import 'package:habit_tracker/features/profile/data/models/duel_model.dart';
import 'package:habit_tracker/features/profile/data/models/friend_request_model.dart';
import 'package:habit_tracker/features/profile/data/models/leaderboard_entry_model.dart';
import 'package:habit_tracker/features/profile/data/models/user_profile_model.dart';
import 'package:habit_tracker/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:habit_tracker/features/profile/domain/entities/league_tier.dart';
import 'package:habit_tracker/features/profile/presentation/providers/profile_providers.dart';

class _HangingFirestoreService implements FirestoreService {
  final Completer<void> _neverCompletes = Completer<void>();

  @override
  bool get isUserLoggedIn => true;

  @override
  Future<Map<String, String>> downloadHabitHistory() async {
    await _neverCompletes.future;
    return const {};
  }

  @override
  Future<void> uploadHabits(
    List<HabitModel> habits, {
    String? startDay,
    Map<String, DateTime>? createdAtOverrides,
    bool hasExistingUserDoc = true,
    bool forceUpdateDisplayName = false,
  }) async {
    await _neverCompletes.future;
  }

  @override
  Future<void> uploadHabitCompletion(
    String habitId,
    String date,
    bool isCompleted, {
    String? completionRate,
    bool rethrowOnError = false,
  }) async {
    await _neverCompletes.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthRepository implements AuthRepository {
  final AuthEntity? _user;
  _FakeAuthRepository(this._user);

  @override
  AuthEntity? get currentUser => _user;

  @override
  Stream<AuthEntity?> get authStateChanges => Stream.value(_user);

  @override
  Future<Either<Failure, bool>> getSkipLoginStatus() async =>
      Right(_user == null);

  @override
  Future<dynamic> noSuchMethod(Invocation invocation) =>
      super.noSuchMethod(invocation);
}

class _HangingProfileRemoteDataSource implements ProfileRemoteDataSource {
  final Completer<void> _neverCompletes = Completer<void>();

  @override
  Future<Map<String, DateTime>> fetchUnlockedBadgeDates({
    required String uid,
  }) async {
    await _neverCompletes.future;
    return const {};
  }

  @override
  Future<String?> fetchUserDisplayName({required String uid}) async {
    await _neverCompletes.future;
    return null;
  }

  @override
  Future<ProfileCustomizationLocalData?> fetchUserCustomization({
    required String uid,
  }) async {
    await _neverCompletes.future;
    return null;
  }

  @override
  Future<int> fetchCheerCount({required String uid}) async {
    await _neverCompletes.future;
    return 0;
  }

  @override
  Future<List<String>> fetchRivalUids({required String uid}) async {
    await _neverCompletes.future;
    return const [];
  }

  @override
  Future<void> upsertPublicProfile(
    UserProfileModel profile, {
    required String weekKey,
  }) async {
    await _neverCompletes.future;
  }

  @override
  Future<void> upsertUnlockedBadges({
    required String uid,
    required List<BadgeModel> badges,
  }) async {
    await _neverCompletes.future;
  }

  @override
  Future<List<LeaderboardEntryModel>> fetchLeaderboard({
    required bool weekly,
    required String weekKey,
    LeagueTier? league,
    int limit = 30,
    String? currentUid,
  }) async {
    await _neverCompletes.future;
    return const [];
  }

  @override
  Future<List<DuelModel>> fetchDuelsForUser({
    required String uid,
    required String weekKey,
  }) async {
    await _neverCompletes.future;
    return const [];
  }

  @override
  Future<List<FriendRequestModel>> fetchFriendRequestsForUser({
    required String uid,
  }) async {
    await _neverCompletes.future;
    return const [];
  }

  @override
  Stream<List<FriendRequestModel>> watchIncomingFriendRequests({
    required String uid,
  }) => const Stream.empty();

  @override
  Stream<List<DuelModel>> watchDuelsForUser({
    required String uid,
    required String weekKey,
  }) => const Stream.empty();

  @override
  Stream<LeaderboardEntryModel?> watchPublicProfile({
    required String uid,
    required String weekKey,
    String? currentUid,
  }) => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Weak/Stalled Network Startup Performance', () {
    test(
      'HabitNotifier displays local habits & heatmap immediately even when Firestore hangs',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final storage = KeyValueStorage(db);
        await storage.init();

        final localDs = HabitSqlLocalDataSource(db);
        await localDs.init();

        final now = DateTime.now();
        await localDs.saveLastResetDate(now);
        await localDs.saveHabits([
          HabitModel(
            id: 'h1',
            name: 'Read 10 pages',
            isCompleted: true,
            createdAt: now,
            completedAt: now,
            index: 0,
          ),
        ]);

        final hangingFirestore = _HangingFirestoreService();
        final habitRepo = HabitRepositoryImpl(
          localDataSource: localDs,
          firestoreService: hangingFirestore,
        );

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            keyValueStorageProvider.overrideWithValue(storage),
            firestoreServiceProvider.overrideWithValue(hangingFirestore),
            habitLocalDataSourceProvider.overrideWithValue(localDs),
            habitRepositoryProvider.overrideWithValue(habitRepo),
          ],
        );
        addTearDown(container.dispose);

        final stopwatch = Stopwatch()..start();
        container.read(habitNotifierProvider);

        // Wait for microtask initialization to finish without waiting for 5s network timeout.
        await Future<void>.delayed(const Duration(milliseconds: 250));
        stopwatch.stop();

        final habitState = container.read(habitNotifierProvider);
        expect(habitState.isInitialized, isTrue);
        expect(habitState.isLoading, isFalse);
        expect(habitState.habits.length, 1);
        expect(habitState.habits.first.name, 'Read 10 pages');
        expect(stopwatch.elapsedMilliseconds, lessThan(1000));
      },
    );

    test(
      'HabitNotifier completes daily reset locally without blocking on Firestore uploads',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final storage = KeyValueStorage(db);
        await storage.init();

        final localDs = HabitSqlLocalDataSource(db);
        await localDs.init();

        final now = DateTime.now();
        final yesterday = DateTime(now.year, now.month, now.day - 1);
        await localDs.saveLastResetDate(yesterday);
        await localDs.saveHabits([
          HabitModel(
            id: 'h1',
            name: 'Morning Run',
            isCompleted: true,
            createdAt: yesterday,
            completedAt: yesterday,
            index: 0,
          ),
        ]);

        final hangingFirestore = _HangingFirestoreService();
        final habitRepo = HabitRepositoryImpl(
          localDataSource: localDs,
          firestoreService: hangingFirestore,
        );

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            keyValueStorageProvider.overrideWithValue(storage),
            firestoreServiceProvider.overrideWithValue(hangingFirestore),
            habitLocalDataSourceProvider.overrideWithValue(localDs),
            habitRepositoryProvider.overrideWithValue(habitRepo),
          ],
        );
        addTearDown(container.dispose);

        final stopwatch = Stopwatch()..start();
        container.read(habitNotifierProvider);

        await Future<void>.delayed(const Duration(milliseconds: 300));
        stopwatch.stop();

        final habitState = container.read(habitNotifierProvider);
        expect(habitState.isInitialized, isTrue);
        expect(habitState.isLoading, isFalse);
        expect(habitState.habits.length, 1);
        expect(habitState.habits.first.isCompleted, isFalse);
        expect(stopwatch.elapsedMilliseconds, lessThan(1000));
      },
    );

    test(
      'ProfileNotifier resolves immediately with local data when cache is empty and network hangs',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final storage = KeyValueStorage(db);
        await storage.init();

        final localDs = HabitSqlLocalDataSource(db);
        await localDs.init();

        final now = DateTime.now();
        await localDs.saveHabits([
          HabitModel(
            id: 'h1',
            name: 'Meditation',
            isCompleted: true,
            createdAt: now,
            completedAt: now,
            index: 0,
          ),
        ]);

        final hangingFirestore = _HangingFirestoreService();
        final habitRepo = HabitRepositoryImpl(
          localDataSource: localDs,
          firestoreService: hangingFirestore,
        );

        final profileLocal = ProfileLocalDataSourceImpl(storage: storage);
        final hangingRemote = _HangingProfileRemoteDataSource();
        const user = AuthEntity(uid: 'u1', displayName: 'Dexter');
        final profileRepo = ProfileRepositoryImpl(
          localDataSource: profileLocal,
          remoteDataSource: hangingRemote,
          habitRepository: habitRepo,
          currentUserProvider: () => user,
        );

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            keyValueStorageProvider.overrideWithValue(storage),
            firestoreServiceProvider.overrideWithValue(hangingFirestore),
            habitLocalDataSourceProvider.overrideWithValue(localDs),
            habitRepositoryProvider.overrideWithValue(habitRepo),
            authRepositoryProvider.overrideWithValue(_FakeAuthRepository(user)),
            profileRepositoryProvider.overrideWithValue(profileRepo),
          ],
        );
        addTearDown(container.dispose);

        final stopwatch = Stopwatch()..start();
        final profileState = await container
            .read(profileNotifierProvider.future)
            .timeout(const Duration(seconds: 2));
        stopwatch.stop();

        expect(profileState.bundle, isNotNull);
        expect(profileState.bundle!.profile.uid, 'u1');
        expect(profileState.isLoading, isFalse);
        expect(stopwatch.elapsedMilliseconds, lessThan(1000));
      },
    );
  });
}
