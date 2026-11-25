import 'package:dartz/dartz.dart';
import 'package:drift/native.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/database/database_provider.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/providers/core_providers.dart';
import 'package:habit_tracker/core/storage/key_value_storage.dart';
import 'package:habit_tracker/features/auth/domain/entities/auth_entity.dart';
import 'package:habit_tracker/features/auth/domain/repositories/auth_repository.dart';
import 'package:habit_tracker/features/auth/presentation/providers/auth_providers.dart';
import 'package:habit_tracker/features/home/domain/entities/habit_entity.dart';
import 'package:habit_tracker/features/home/domain/repositories/habit_repository.dart';
import 'package:habit_tracker/features/home/presentation/providers/habit_providers.dart';
import 'package:habit_tracker/features/profile/data/datasources/profile_local_datasource.dart';
import 'package:habit_tracker/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:habit_tracker/features/profile/data/datasources/profile_score_calculator.dart';
import 'package:habit_tracker/features/profile/data/models/badge_model.dart';
import 'package:habit_tracker/features/profile/data/models/leaderboard_entry_model.dart';
import 'package:habit_tracker/features/profile/data/models/user_profile_model.dart';
import 'package:habit_tracker/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:habit_tracker/features/profile/domain/entities/badge_entity.dart';
import 'package:habit_tracker/features/profile/domain/entities/league_tier.dart';
import 'package:habit_tracker/features/profile/presentation/pages/leaderboard_page.dart';
import 'package:habit_tracker/features/profile/presentation/pages/profile_page.dart';
import 'package:habit_tracker/features/profile/presentation/pages/streak_journey_page.dart';
import 'package:habit_tracker/features/profile/presentation/providers/profile_providers.dart';
import 'package:habit_tracker/features/profile/presentation/widgets/badges_section_card.dart';
import 'package:habit_tracker/features/profile/presentation/widgets/profile_celebration_helper.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';

class FakeHabitRepository implements HabitRepository {
  List<HabitEntity> habits = [];
  Map<DateTime, int> heatmapData = {};

  @override
  Future<Either<Failure, List<HabitEntity>>> getHabits() async => Right(habits);

  @override
  Future<Either<Failure, Map<DateTime, int>>> getHeatmapData() async =>
      Right(heatmapData);

  @override
  bool isUserLoggedIn() => false;

  @override
  Future<Either<Failure, DateTime?>> getLastResetDate() async =>
      Right(DateTime.now());

  @override
  Future<Either<Failure, void>> saveLastResetDate(DateTime date) async =>
      const Right(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAuthRepository implements AuthRepository {
  AuthEntity? user;
  FakeAuthRepository([this.user]);

  @override
  AuthEntity? get currentUser => user;

  @override
  Stream<AuthEntity?> get authStateChanges => Stream.value(user);

  @override
  Future<Either<Failure, bool>> getSkipLoginStatus() async =>
      Right(user == null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeProfileRemoteDataSource implements ProfileRemoteDataSource {
  UserProfileModel? lastUpsertedProfile;
  String? lastUpsertedWeekKey;
  List<LeaderboardEntryModel> weeklyEntries = [];
  List<LeaderboardEntryModel> allTimeEntries = [];
  Map<String, DateTime> cloudBadgeDates = {};
  List<BadgeModel> upsertedBadges = [];
  int upsertBadgesCalls = 0;
  String? cloudDisplayName;
  String? lastUpdatedDisplayName;
  bool shouldThrow = false;

  @override
  Future<void> upsertPublicProfile(
    UserProfileModel profile, {
    required String weekKey,
  }) async {
    if (shouldThrow) throw Exception('Network unavailable');
    lastUpsertedProfile = profile;
    lastUpsertedWeekKey = weekKey;
  }

  @override
  Future<List<LeaderboardEntryModel>> fetchLeaderboard({
    required bool weekly,
    required String weekKey,
    int limit = 30,
    String? currentUid,
  }) async {
    if (shouldThrow) throw Exception('Network unavailable');
    return weekly ? weeklyEntries : allTimeEntries;
  }

  @override
  Future<Map<String, DateTime>> fetchUnlockedBadgeDates({
    required String uid,
  }) async {
    if (shouldThrow) throw Exception('Network unavailable');
    return Map<String, DateTime>.from(cloudBadgeDates);
  }

  @override
  Future<void> upsertUnlockedBadges({
    required String uid,
    required List<BadgeModel> badges,
  }) async {
    if (shouldThrow) throw Exception('Network unavailable');
    upsertBadgesCalls++;
    upsertedBadges = List<BadgeModel>.from(badges);
    for (final badge in badges) {
      if (badge.unlockedAt != null) {
        cloudBadgeDates[badge.id] = badge.unlockedAt!;
      }
    }
  }

  @override
  Future<String?> fetchUserDisplayName({required String uid}) async {
    if (shouldThrow) throw Exception('Network unavailable');
    return cloudDisplayName;
  }

  @override
  Future<void> updateUserDisplayName({
    required String uid,
    required String displayName,
  }) async {
    if (shouldThrow) throw Exception('Network unavailable');
    lastUpdatedDisplayName = displayName;
    cloudDisplayName = displayName;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ProfileScoreCalculator', () {
    test('caps daily XP by completion rate regardless of habit count', () {
      final now = DateTime(2026, 11, 25, 10, 0);

      final twoHabits = List.generate(
        2,
        (i) => HabitEntity(
          id: 'h_$i',
          name: 'Habit $i',
          isCompleted: true,
          createdAt: now,
        ),
      );

      final twentyHabits = List.generate(
        20,
        (i) => HabitEntity(
          id: 'many_$i',
          name: 'Habit $i',
          isCompleted: true,
          createdAt: now,
        ),
      );

      final profileTwo = ProfileScoreCalculator.calculate(
        uid: 'u1',
        displayName: 'User',
        isGuest: false,
        habits: twoHabits,
        heatmapData: const {},
        now: now,
      );

      final profileTwenty = ProfileScoreCalculator.calculate(
        uid: 'u1',
        displayName: 'User',
        isGuest: false,
        habits: twentyHabits,
        heatmapData: const {},
        now: now,
      );

      expect(profileTwo.totalXp, 105); // 10*8 + 25 perfect day bonus
      expect(profileTwenty.totalXp, profileTwo.totalXp);
      expect(profileTwo.perfectDaysCount, 1);
      expect(profileTwo.currentStreak, 1);

      // Partial completions on 20 habits still grant smooth per-habit XP
      final partialTwenty = List.generate(
        20,
        (i) => HabitEntity(
          id: 'many_$i',
          name: 'Habit $i',
          isCompleted: i < 2,
          createdAt: now,
        ),
      );
      final partialProfile = ProfileScoreCalculator.calculate(
        uid: 'u1',
        displayName: 'User',
        isGuest: false,
        habits: partialTwenty,
        heatmapData: const {},
        now: now,
      );
      expect(partialProfile.totalXp, 8);
    });

    test('applies streak multiplier and preserves badge unlock timestamps', () {
      final now = DateTime(2026, 11, 25, 12, 0);
      final Map<DateTime, int> heatmap = {};
      for (int i = 0; i < 8; i++) {
        heatmap[DateTime(2026, 11, 25 - i)] = 10;
      }

      final previousUnlock = DateTime(2026, 11, 20);
      final previousBadges = [
        BadgeEntity(
          id: 'first_step',
          category: BadgeCategory.milestone,
          rarity: BadgeRarity.common,
          targetValue: 1,
          currentValue: 1,
          isUnlocked: true,
          unlockedAt: previousUnlock,
        ),
      ];

      final profile = ProfileScoreCalculator.calculate(
        uid: 'u1',
        displayName: 'Streak Pro',
        isGuest: false,
        habits: [
          HabitEntity(
            id: 'h1',
            name: 'Read',
            isCompleted: true,
            createdAt: now,
          ),
        ],
        heatmapData: heatmap,
        previousBadges: previousBadges,
        now: now,
      );

      // Days 1..6: 105 XP each (630); days 7..8: round(105 * 1.1) = 116 each (232) -> 862 XP
      expect(profile.currentStreak, 8);
      expect(profile.bestStreak, 8);
      expect(profile.totalXp, 862);
      expect(profile.level, greaterThan(1));

      final firstStep = profile.badges.firstWhere((b) => b.id == 'first_step');
      expect(firstStep.isUnlocked, isTrue);
      expect(firstStep.unlockedAt, previousUnlock);

      final streak7 = profile.badges.firstWhere((b) => b.id == 'streak_7');
      expect(streak7.isUnlocked, isTrue);

      expect(profile.streakMilestones.length, 8);
      expect(profile.unlockedStreakMilestonesCount, 3); // 3, 5, 7 unlocked
      final next14 = profile.streakMilestones.firstWhere(
        (m) => m.id == 'streak_14',
      );
      expect(next14.isUnlocked, isFalse);
      expect(next14.currentValue, 8);
    });
  });

  group('ProfileLocalDataSource & ProfileRepositoryImpl', () {
    late AppDatabase db;
    late KeyValueStorage storage;
    late ProfileLocalDataSourceImpl localDataSource;
    late FakeProfileRemoteDataSource remoteDataSource;
    late FakeHabitRepository habitRepo;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      storage = KeyValueStorage(db);
      await storage.init();
      localDataSource = ProfileLocalDataSourceImpl(storage: storage);
      remoteDataSource = FakeProfileRemoteDataSource();
      habitRepo = FakeHabitRepository();
    });

    tearDown(() async {
      await db.close();
    });

    test('toPublicFirestoreMap omits email and private fields', () {
      const model = UserProfileModel(
        uid: 'user_123',
        displayName: 'Dexter',
        email: 'secret@example.com',
        totalXp: 500,
        weeklyXp: 200,
        level: 3,
        xpIntoCurrentLevel: 150,
        xpNeededForNextLevel: 250,
        currentStreak: 5,
        bestStreak: 10,
        totalHabitsCount: 4,
        completedTodayCount: 4,
        totalActiveDays: 10,
        perfectDaysCount: 5,
        league: LeagueTier.silver,
        badges: [],
        isGuest: false,
      );

      final publicMap = model.toPublicFirestoreMap(weekKey: '2026-W48');
      expect(publicMap.containsKey('email'), isFalse);
      expect(publicMap['uid'], 'user_123');
      expect(publicMap['weeklyXp'], 200);
      expect(publicMap['weekKey'], '2026-W48');
    });

    test('syncs public profile and ranks logged-in user against leaderboard', () async {
      final now = DateTime.now();
      habitRepo.habits = [
        HabitEntity(
          id: 'h1',
          name: 'Workout',
          isCompleted: true,
          createdAt: now,
        ),
      ];
      remoteDataSource.weeklyEntries = [
        const LeaderboardEntryModel(
          uid: 'rival_1',
          displayName: 'Rival',
          weeklyXp: 400,
          totalXp: 1200,
          level: 6,
          currentStreak: 12,
          league: LeagueTier.gold,
          rank: 1,
        ),
      ];
      remoteDataSource.allTimeEntries = remoteDataSource.weeklyEntries;

      final repo = ProfileRepositoryImpl(
        localDataSource: localDataSource,
        remoteDataSource: remoteDataSource,
        habitRepository: habitRepo,
        currentUserProvider: () => const AuthEntity(
          uid: 'user_1',
          email: 'user@example.com',
          displayName: 'Ali',
        ),
      );

      final result = await repo.getProfileBundle(syncRemote: true);
      expect(result.isRight(), isTrue);

      final bundle = result.getOrElse(() => throw StateError('unexpected'));
      expect(bundle.isCloudSynced, isTrue);
      expect(bundle.profile.displayName, 'Ali');
      expect(bundle.profile.weeklyRank, 2);
      expect(bundle.weeklyLeaderboard.length, 2);
      expect(bundle.weeklyLeaderboard[1].isCurrentUser, isTrue);
      expect(remoteDataSource.lastUpsertedProfile?.uid, 'user_1');
      expect(localDataSource.getCachedProfileBundle(), isNotNull);
    });

    test('falls back gracefully when cloud sync throws', () async {
      remoteDataSource.shouldThrow = true;
      habitRepo.habits = [
        HabitEntity(
          id: 'h1',
          name: 'Study',
          isCompleted: true,
          createdAt: DateTime.now(),
        ),
      ];

      final repo = ProfileRepositoryImpl(
        localDataSource: localDataSource,
        remoteDataSource: remoteDataSource,
        habitRepository: habitRepo,
        currentUserProvider: () => const AuthEntity(
          uid: 'user_1',
          displayName: 'Ali',
        ),
      );

      final result = await repo.getProfileBundle(syncRemote: true);
      expect(result.isRight(), isTrue);

      final bundle = result.getOrElse(() => throw StateError('unexpected'));
      expect(bundle.isCloudSynced, isFalse);
      expect(bundle.profile.totalXp, 105);
      expect(bundle.weeklyLeaderboard.length, 1);
      expect(bundle.weeklyLeaderboard.first.rank, 1);
    });

    test('persists newly unlocked badge dates to cloud and restores them on empty cache', () async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      habitRepo.habits = [
        HabitEntity(
          id: 'h1',
          name: 'Read',
          isCompleted: true,
          createdAt: now,
        ),
      ];
      habitRepo.heatmapData = {
        today: 10,
        today.subtract(const Duration(days: 1)): 10,
        today.subtract(const Duration(days: 2)): 10,
      };

      final repo = ProfileRepositoryImpl(
        localDataSource: localDataSource,
        remoteDataSource: remoteDataSource,
        habitRepository: habitRepo,
        currentUserProvider: () => const AuthEntity(
          uid: 'user_1',
          displayName: 'Ali',
        ),
      );

      // 1. Initial sync uploads newly unlocked badges & streak milestones
      final firstResult = await repo.getProfileBundle(syncRemote: true);
      expect(firstResult.isRight(), isTrue);
      expect(remoteDataSource.upsertBadgesCalls, 1);
      expect(
        remoteDataSource.cloudBadgeDates.keys,
        containsAll(['first_step', 'perfect_day', 'streak_3']),
      );

      // 2. Subsequent sync skips redundant uploads when no new badges unlock
      final secondResult = await repo.getProfileBundle(syncRemote: true);
      expect(secondResult.isRight(), isTrue);
      expect(remoteDataSource.upsertBadgesCalls, 1);

      // 3. Simulate fresh install / cleared local cache with older cloud unlock dates
      await localDataSource.clearCachedProfile();
      final historicalDate = DateTime(2025, 1, 15, 9, 30);
      remoteDataSource.cloudBadgeDates['first_step'] = historicalDate;

      final restoredResult = await repo.getProfileBundle(syncRemote: true);
      final restoredBundle = restoredResult.getOrElse(
        () => throw StateError('unexpected'),
      );
      final restoredFirstStep = restoredBundle.profile.badges.firstWhere(
        (b) => b.id == 'first_step',
      );
      expect(restoredFirstStep.isUnlocked, isTrue);
      expect(restoredFirstStep.unlockedAt, historicalDate);
    });

    test('updateDisplayName validates, persists locally & remotely, and updates leaderboard', () async {
      final repo = ProfileRepositoryImpl(
        localDataSource: localDataSource,
        remoteDataSource: remoteDataSource,
        habitRepository: habitRepo,
        currentUserProvider: () => const AuthEntity(
          uid: 'user_1',
          displayName: 'Original Name',
        ),
      );

      final emptyResult = await repo.updateDisplayName('   ');
      expect(emptyResult.isLeft(), isTrue);

      final tooLongResult = await repo.updateDisplayName('A' * 81);
      expect(tooLongResult.isLeft(), isTrue);

      final okResult = await repo.updateDisplayName('  Cosmic Hero  ');
      expect(okResult.isRight(), isTrue);

      final bundle = okResult.getOrElse(() => throw StateError('unexpected'));
      expect(bundle.profile.displayName, 'Cosmic Hero');
      expect(remoteDataSource.lastUpdatedDisplayName, 'Cosmic Hero');
      expect(remoteDataSource.lastUpsertedProfile?.displayName, 'Cosmic Hero');
      expect(localDataSource.getCustomDisplayName('user_1'), 'Cosmic Hero');
      expect(
        bundle.weeklyLeaderboard.firstWhere((e) => e.isCurrentUser).displayName,
        'Cosmic Hero',
      );
    });
  });

  group('ProfilePage Widget Tests', () {
    testWidgets('renders score, badges, leaderboard and switches tabs', (
      tester,
    ) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final storage = KeyValueStorage(db);
      await storage.init();

      final habitRepo = FakeHabitRepository()
        ..habits = [
          HabitEntity(
            id: 'h1',
            name: 'Meditate',
            isCompleted: true,
            createdAt: DateTime.now(),
          ),
        ];

      final remote = FakeProfileRemoteDataSource()
        ..weeklyEntries = [
          const LeaderboardEntryModel(
            uid: 'peer_1',
            displayName: 'Sara',
            weeklyXp: 500,
            totalXp: 900,
            level: 4,
            currentStreak: 9,
            bestStreak: 15,
            unlockedBadgesCount: 5,
            league: LeagueTier.gold,
            rank: 1,
          ),
        ]
        ..allTimeEntries = [
          const LeaderboardEntryModel(
            uid: 'peer_1',
            displayName: 'Sara',
            weeklyXp: 500,
            totalXp: 2500,
            level: 9,
            currentStreak: 9,
            bestStreak: 20,
            unlockedBadgesCount: 8,
            league: LeagueTier.gold,
            rank: 1,
          ),
        ];

      final profileRepo = ProfileRepositoryImpl(
        localDataSource: ProfileLocalDataSourceImpl(storage: storage),
        remoteDataSource: remote,
        habitRepository: habitRepo,
        currentUserProvider: () => const AuthEntity(
          uid: 'me',
          displayName: 'Dexter',
        ),
      );

      final fakeAuthRepo = FakeAuthRepository(
        const AuthEntity(uid: 'me', displayName: 'Dexter'),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            keyValueStorageProvider.overrideWithValue(storage),
            habitRepositoryProvider.overrideWithValue(habitRepo),
            authRepositoryProvider.overrideWithValue(fakeAuthRepo),
            profileRepositoryProvider.overrideWithValue(profileRepo),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: const [
              S.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
            home: const ProfilePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Dexter'), findsWidgets);
      expect(find.text('105'), findsWidgets);
      expect(find.byType(SvgPicture), findsWidgets);

      // Scroll down to leaderboard section
      await tester.scrollUntilVisible(
        find.text('Sara'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Sara'), findsOneWidget);
      expect(find.text('500 XP'), findsNWidgets(2));

      // Tap competitor row to open competitor preview dialog
      await tester.tap(find.text('Sara'));
      await tester.pumpAndSettle();
      expect(find.text('Gold League'), findsOneWidget);
      expect(find.text('900'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // Switch to All Time tab
      await tester.ensureVisible(find.text('All Time'));
      await tester.tap(find.text('All Time'));
      await tester.pumpAndSettle();
      expect(find.text('2500 XP'), findsNWidgets(2));

      // Scroll back to badge and tap to open details dialog
      await tester.scrollUntilVisible(
        find.text('First Step'),
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('First Step'));
      await tester.pumpAndSettle();
      expect(find.text('Unlocked'), findsOneWidget);
    });

    testWidgets(
      'LeaderboardPage displays strictly top 10 with progress and pins current user outside top 10',
      (tester) async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final storage = KeyValueStorage(db);
        await storage.init();

        final habitRepo = FakeHabitRepository()
          ..habits = [
            HabitEntity(
              id: 'h1',
              name: 'Run',
              isCompleted: true,
              createdAt: DateTime.now(),
            ),
          ];

        final competitors = List.generate(
          12,
          (i) => LeaderboardEntryModel(
            uid: 'peer_${i + 1}',
            displayName: 'Player ${i + 1}',
            weeklyXp: 1000 - (i * 50),
            totalXp: 3000 - (i * 100),
            level: 10 - (i ~/ 2),
            currentStreak: 12 - i,
            bestStreak: 20,
            unlockedBadgesCount: 6,
            league: LeagueTier.gold,
            rank: i + 1,
          ),
        );

        final remote = FakeProfileRemoteDataSource()
          ..weeklyEntries = competitors
          ..allTimeEntries = competitors;

        final profileRepo = ProfileRepositoryImpl(
          localDataSource: ProfileLocalDataSourceImpl(storage: storage),
          remoteDataSource: remote,
          habitRepository: habitRepo,
          currentUserProvider: () => const AuthEntity(
            uid: 'me',
            displayName: 'Dexter',
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              keyValueStorageProvider.overrideWithValue(storage),
              habitRepositoryProvider.overrideWithValue(habitRepo),
              authRepositoryProvider.overrideWithValue(
                FakeAuthRepository(
                  const AuthEntity(uid: 'me', displayName: 'Dexter'),
                ),
              ),
              profileRepositoryProvider.overrideWithValue(profileRepo),
            ],
            child: MaterialApp(
              locale: const Locale('en'),
              localizationsDelegates: const [
                S.delegate,
                GlobalWidgetsLocalizations.delegate,
              ],
              supportedLocales: S.delegate.supportedLocales,
              home: const LeaderboardPage(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Top 10 Ranking'), findsOneWidget);
        expect(find.text('Top 10'), findsOneWidget);
        expect(find.text('Player 1'), findsOneWidget);
        expect(find.text('100% of #1'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Player 10'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        expect(find.text('Player 10'), findsOneWidget);
        expect(find.text('Player 11'), findsNothing);
        expect(find.text('Player 12'), findsNothing);

        // Current user (#13 with 105 XP) is pinned below Top 10
        await tester.scrollUntilVisible(
          find.text('Dexter'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Your Rank'), findsOneWidget);
        expect(find.text('Dexter'), findsOneWidget);
      },
    );

    testWidgets(
      'ProfileCelebrationHelper displays +XP floating toast when habit XP increases',
      (tester) async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final storage = KeyValueStorage(db);
        await storage.init();

        final now = DateTime.now();
        final habitRepo = FakeHabitRepository()
          ..habits = [
            HabitEntity(
              id: 'h1',
              name: 'Read',
              isCompleted: false,
              createdAt: now,
            ),
            HabitEntity(
              id: 'h2',
              name: 'Walk',
              isCompleted: false,
              createdAt: now,
            ),
          ];

        final profileRepo = ProfileRepositoryImpl(
          localDataSource: ProfileLocalDataSourceImpl(storage: storage),
          remoteDataSource: FakeProfileRemoteDataSource(),
          habitRepository: habitRepo,
          currentUserProvider: () => null,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              keyValueStorageProvider.overrideWithValue(storage),
              habitRepositoryProvider.overrideWithValue(habitRepo),
              authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
              profileRepositoryProvider.overrideWithValue(profileRepo),
            ],
            child: MaterialApp(
              locale: const Locale('en'),
              localizationsDelegates: const [
                S.delegate,
                GlobalWidgetsLocalizations.delegate,
              ],
              supportedLocales: S.delegate.supportedLocales,
              home: Scaffold(
                body: Consumer(
                  builder: (context, ref, _) {
                    ProfileCelebrationHelper.attach(ref, context);
                    return ElevatedButton(
                      onPressed: () {
                        habitRepo.habits = [
                          habitRepo.habits[0].copyWith(isCompleted: true),
                          habitRepo.habits[1],
                        ];
                        ref
                            .read(profileNotifierProvider.notifier)
                            .refreshProfile(syncRemote: false);
                      },
                      child: const Text('Complete'),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        await tester.tap(find.text('Complete'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.textContaining('+40 XP'), findsOneWidget);

        // Allow toast auto-dismiss timer to complete cleanly before teardown
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
      },
    );

    test(
      'ProfileNotifier schedules debounced cloud sync when logged-in habit state changes',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final storage = KeyValueStorage(db);
        await storage.init();

        final now = DateTime.now();
        final habitRepo = FakeHabitRepository()
          ..habits = [
            HabitEntity(
              id: 'h1',
              name: 'Code',
              isCompleted: false,
              createdAt: now,
            ),
          ];
        final remote = FakeProfileRemoteDataSource();
        final profileRepo = ProfileRepositoryImpl(
          localDataSource: ProfileLocalDataSourceImpl(storage: storage),
          remoteDataSource: remote,
          habitRepository: habitRepo,
          currentUserProvider: () => const AuthEntity(
            uid: 'cloud_user',
            displayName: 'Dexter',
          ),
        );

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            keyValueStorageProvider.overrideWithValue(storage),
            habitRepositoryProvider.overrideWithValue(habitRepo),
            authRepositoryProvider.overrideWithValue(
              FakeAuthRepository(
                const AuthEntity(uid: 'cloud_user', displayName: 'Dexter'),
              ),
            ),
            profileRepositoryProvider.overrideWithValue(profileRepo),
          ],
        );
        addTearDown(container.dispose);

        await container.read(authNotifierProvider.future);
        await container.read(profileNotifierProvider.future);
        remote.lastUpsertedProfile = null;

        // Trigger habit state change in HabitNotifier
        habitRepo.habits = [
          habitRepo.habits.first.copyWith(isCompleted: true),
        ];
        await container.read(habitNotifierProvider.notifier).refreshData();

        // Wait past ProfileNotifier.cloudSyncDebounce (2s)
        await Future<void>.delayed(const Duration(milliseconds: 2300));

        expect(remote.lastUpsertedProfile?.uid, 'cloud_user');
        expect(remote.lastUpsertedProfile?.totalXp, 105);
      },
    );

    testWidgets(
      'StreakJourneyPage renders 5-day timeline, next mystery silhouette, and unlocked medallions',
      (tester) async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final storage = KeyValueStorage(db);
        await storage.init();

        final now = DateTime.now();
        final Map<DateTime, int> heatmap = {};
        for (int i = 0; i < 8; i++) {
          final d = DateTime(now.year, now.month, now.day - i);
          heatmap[d] = 10;
        }

        final habitRepo = FakeHabitRepository()
          ..habits = [
            HabitEntity(
              id: 'h1',
              name: 'Workout',
              isCompleted: true,
              createdAt: now,
            ),
          ]
          ..heatmapData = heatmap;

        final profileRepo = ProfileRepositoryImpl(
          localDataSource: ProfileLocalDataSourceImpl(storage: storage),
          remoteDataSource: FakeProfileRemoteDataSource(),
          habitRepository: habitRepo,
          currentUserProvider: () => const AuthEntity(
            uid: 'u1',
            displayName: 'Dexter',
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              keyValueStorageProvider.overrideWithValue(storage),
              habitRepositoryProvider.overrideWithValue(habitRepo),
              authRepositoryProvider.overrideWithValue(
                FakeAuthRepository(
                  const AuthEntity(uid: 'u1', displayName: 'Dexter'),
                ),
              ),
              profileRepositoryProvider.overrideWithValue(profileRepo),
            ],
            child: MaterialApp(
              locale: const Locale('en'),
              localizationsDelegates: const [
                S.delegate,
                GlobalWidgetsLocalizations.delegate,
              ],
              supportedLocales: S.delegate.supportedLocales,
              home: const StreakJourneyPage(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Hero streak number + 5-day timeline (6, 7, 8, 9, 10)
        expect(find.text('8'), findsNWidgets(2));
        expect(find.text('6'), findsOneWidget);
        expect(find.text('7'), findsOneWidget);
        expect(find.text('9'), findsOneWidget);
        expect(find.text('10'), findsOneWidget);

        // Next mysterious milestone (14-Day Streak: 8/14 days)
        expect(find.text('14-Day Streak'), findsOneWidget);
        expect(find.text('8/14 days'), findsOneWidget);

        // Unlocked cosmic medallions (Row 1 visible; Row 2 scrolls into view)
        expect(find.text('Week Warrior'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('5-Day Streak'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('5-Day Streak'), findsOneWidget);

        // Scroll down to inspect distant mystery crests
        await tester.drag(
          find.byType(CustomScrollView),
          const Offset(0, -600),
        );
        await tester.pumpAndSettle();
        expect(find.text('Mystery Crest'), findsWidgets);
        expect(find.text('???'), findsWidgets);
      },
    );

    testWidgets('allows editing display name / nickname from ProfileHeaderCard', (
      tester,
    ) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final storage = KeyValueStorage(db);
      await storage.init();

      final habitRepo = FakeHabitRepository();
      final remote = FakeProfileRemoteDataSource();
      final local = ProfileLocalDataSourceImpl(storage: storage);
      final profileRepo = ProfileRepositoryImpl(
        localDataSource: local,
        remoteDataSource: remote,
        habitRepository: habitRepo,
        currentUserProvider: () => const AuthEntity(
          uid: 'user_edit',
          displayName: 'Old Name',
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            keyValueStorageProvider.overrideWithValue(storage),
            habitRepositoryProvider.overrideWithValue(habitRepo),
            authRepositoryProvider.overrideWithValue(
              FakeAuthRepository(
                const AuthEntity(uid: 'user_edit', displayName: 'Old Name'),
              ),
            ),
            profileRepositoryProvider.overrideWithValue(profileRepo),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: const [
              S.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
            home: const ProfilePage(),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Old Name'), findsWidgets);

      await tester.tap(find.byIcon(Icons.edit_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Edit Nickname'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Star Runner');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Star Runner'), findsWidgets);
      expect(remote.lastUpdatedDisplayName, 'Star Runner');
    });

    testWidgets(
      'BadgesSectionCard shows compact preview and opens filterable all-badges sheet',
      (tester) async {
        final badges = [
          const BadgeEntity(
            id: 'first_step',
            category: BadgeCategory.milestone,
            rarity: BadgeRarity.common,
            targetValue: 1,
            currentValue: 1,
            isUnlocked: true,
          ),
          const BadgeEntity(
            id: 'streak_3',
            category: BadgeCategory.streak,
            rarity: BadgeRarity.common,
            targetValue: 3,
            currentValue: 2,
            isUnlocked: false,
          ),
          const BadgeEntity(
            id: 'streak_7',
            category: BadgeCategory.streak,
            rarity: BadgeRarity.rare,
            targetValue: 7,
            currentValue: 2,
            isUnlocked: false,
          ),
          const BadgeEntity(
            id: 'streak_30',
            category: BadgeCategory.streak,
            rarity: BadgeRarity.epic,
            targetValue: 30,
            currentValue: 2,
            isUnlocked: false,
          ),
          const BadgeEntity(
            id: 'streak_100',
            category: BadgeCategory.streak,
            rarity: BadgeRarity.legendary,
            targetValue: 100,
            currentValue: 2,
            isUnlocked: false,
          ),
          const BadgeEntity(
            id: 'perfect_day',
            category: BadgeCategory.consistency,
            rarity: BadgeRarity.common,
            targetValue: 1,
            currentValue: 0,
            isUnlocked: false,
          ),
          const BadgeEntity(
            id: 'xp_master',
            category: BadgeCategory.competition,
            rarity: BadgeRarity.legendary,
            targetValue: 2000,
            currentValue: 100,
            isUnlocked: false,
          ),
        ];

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: const [
              S.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: BadgesSectionCard(badges: badges),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Compact preview caps initial badges and offers View all
        expect(find.text('1 / 7 Unlocked'), findsOneWidget);
        expect(find.text('First Step'), findsOneWidget);
        expect(find.text('Clean Sweep'), findsNothing);
        expect(find.text('View all'), findsWidgets);

        // Open full badges bottom sheet
        await tester.tap(find.text('View all').first);
        await tester.pumpAndSettle();

        final sheetFinder = find.byType(DraggableScrollableSheet);
        expect(
          find.descendant(of: sheetFinder, matching: find.text('All')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: sheetFinder, matching: find.text('Unlocked')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: sheetFinder, matching: find.text('Locked')),
          findsOneWidget,
        );

        // Filter to Unlocked only
        await tester.tap(
          find.descendant(of: sheetFinder, matching: find.text('Unlocked')),
        );
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: sheetFinder, matching: find.text('First Step')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: sheetFinder, matching: find.text('XP Master')),
          findsNothing,
        );

        // Filter to Locked only
        await tester.tap(
          find.descendant(of: sheetFinder, matching: find.text('Locked')),
        );
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: sheetFinder, matching: find.text('XP Master')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: sheetFinder, matching: find.text('First Step')),
          findsNothing,
        );
      },
    );
  });
}
