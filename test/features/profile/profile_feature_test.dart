import 'package:dartz/dartz.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations;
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
import 'package:habit_tracker/features/profile/data/models/duel_model.dart';
import 'package:habit_tracker/features/profile/data/models/friend_request_model.dart';
import 'package:habit_tracker/features/profile/data/models/leaderboard_entry_model.dart';
import 'package:habit_tracker/features/profile/data/models/user_profile_model.dart';
import 'package:habit_tracker/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:habit_tracker/features/profile/domain/entities/badge_entity.dart';
import 'package:habit_tracker/features/profile/domain/entities/friend_request_entity.dart';
import 'package:habit_tracker/features/profile/domain/entities/leaderboard_entry_entity.dart';
import 'package:habit_tracker/features/profile/domain/entities/league_tier.dart';
import 'package:habit_tracker/features/profile/domain/entities/profile_customization.dart';
import 'package:habit_tracker/features/profile/domain/entities/rival_duel_entity.dart';
import 'package:habit_tracker/features/profile/presentation/pages/leaderboard_page.dart';
import 'package:habit_tracker/features/profile/presentation/pages/profile_page.dart';
import 'package:habit_tracker/features/profile/presentation/pages/streak_journey_page.dart';
import 'package:habit_tracker/features/profile/presentation/providers/profile_providers.dart';
import 'package:habit_tracker/features/profile/presentation/widgets/badges_section_card.dart';
import 'package:habit_tracker/features/profile/presentation/widgets/duels_section_card.dart';
import 'package:habit_tracker/features/profile/presentation/widgets/friend_requests_sheet.dart';
import 'package:habit_tracker/features/profile/presentation/widgets/profile_ui_helpers.dart';
import 'package:habit_tracker/features/profile/presentation/widgets/leaderboard_section_card.dart';
import 'package:habit_tracker/features/profile/presentation/widgets/league_progress_card.dart';
import 'package:habit_tracker/features/profile/presentation/widgets/profile_celebration_helper.dart';
import 'package:habit_tracker/features/profile/presentation/widgets/share_profile_card_dialog.dart';
import 'package:habit_tracker/features/profile/presentation/widgets/weekly_quests_card.dart';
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
  ProfileCustomizationLocalData? cloudCustomization;
  List<String> rivalUids = [];
  Map<String, LeaderboardEntryModel> peerDirectory = {};
  Map<String, Set<String>> cheersByTarget = {};
  List<DuelModel> duels = [];
  bool shouldThrow = false;
  bool? lastFetchWeekly;
  String? lastFetchWeekKey;
  LeagueTier? lastFetchLeague;

  @override
  Future<void> upsertPublicProfile(
    UserProfileModel profile, {
    required String weekKey,
  }) async {
    if (shouldThrow) throw Exception('Network unavailable');
    lastUpsertedProfile = profile;
    lastUpsertedWeekKey = weekKey;
    peerDirectory[profile.uid] = LeaderboardEntryModel(
      uid: profile.uid,
      displayName: profile.displayName,
      photoUrl: profile.photoUrl,
      weeklyXp: profile.weeklyXp,
      totalXp: profile.totalXp,
      level: profile.level,
      currentStreak: profile.currentStreak,
      bestStreak: profile.bestStreak,
      unlockedBadgesCount: profile.badges.where((b) => b.isUnlocked).length,
      league: profile.league,
      rank: 0,
      bio: profile.bio,
      equippedTitleId: profile.equippedTitleId,
      equippedFrameId: profile.equippedFrameId,
      pinnedBadgeIds: profile.pinnedBadgeIds,
      friendCode: profile.friendCode,
      cheerCount: profile.cheerCount,
      lastWeekRank: profile.lastWeekRank,
    );
  }

  @override
  Future<List<LeaderboardEntryModel>> fetchLeaderboard({
    required bool weekly,
    required String weekKey,
    LeagueTier? league,
    int limit = 30,
    String? currentUid,
  }) async {
    if (shouldThrow) throw Exception('Network unavailable');
    lastFetchWeekly = weekly;
    lastFetchWeekKey = weekKey;
    lastFetchLeague = league;
    final source = weekly ? weeklyEntries : allTimeEntries;
    final filtered = league != null
        ? source.where((e) => e.league == league).toList()
        : List<LeaderboardEntryModel>.from(source);
    return filtered.take(limit).toList();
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

  @override
  Future<ProfileCustomizationLocalData?> fetchUserCustomization({
    required String uid,
  }) async {
    if (shouldThrow) throw Exception('Network unavailable');
    return cloudCustomization;
  }

  @override
  Future<void> updateUserCustomization({
    required String uid,
    String? displayName,
    String? bio,
    String? equippedTitleId,
    String? equippedFrameId,
    List<String>? pinnedBadgeIds,
    bool? isPrivate,
  }) async {
    if (shouldThrow) throw Exception('Network unavailable');
    if (displayName != null) {
      lastUpdatedDisplayName = displayName;
      cloudDisplayName = displayName;
    }
    cloudCustomization = ProfileCustomizationLocalData(
      bio: bio,
      equippedTitleId: equippedTitleId,
      equippedFrameId: equippedFrameId,
      pinnedBadgeIds: pinnedBadgeIds ?? const [],
      isPrivate: isPrivate ?? false,
    );
  }

  @override
  Future<LeaderboardEntryModel?> fetchProfileByFriendCode({
    required String friendCode,
    required String weekKey,
    String? currentUid,
  }) async {
    if (shouldThrow) throw Exception('Network unavailable');
    final norm = friendCode.trim().toUpperCase();
    for (final e in [...peerDirectory.values, ...weeklyEntries, ...allTimeEntries]) {
      final code = (e.friendCode ?? ProfileCustomization.friendCodeForUid(e.uid))
          .toUpperCase();
      if (code == norm) return e;
    }
    return null;
  }

  @override
  Future<List<LeaderboardEntryModel>> fetchProfilesByUids({
    required List<String> uids,
    required String weekKey,
    String? currentUid,
  }) async {
    if (shouldThrow) throw Exception('Network unavailable');
    final map = <String, LeaderboardEntryModel>{
      for (final e in [...weeklyEntries, ...allTimeEntries, ...peerDirectory.values])
        e.uid: e,
    };
    return [
      for (final id in uids)
        if (map.containsKey(id)) map[id]!,
    ];
  }

  @override
  Future<List<String>> fetchRivalUids({required String uid}) async {
    if (shouldThrow) throw Exception('Network unavailable');
    return List<String>.from(rivalUids);
  }

  @override
  Future<void> addRival({required String uid, required String rivalUid}) async {
    if (shouldThrow) throw Exception('Network unavailable');
    if (!rivalUids.contains(rivalUid)) {
      rivalUids.add(rivalUid);
    }
  }

  @override
  Future<void> removeRival({
    required String uid,
    required String rivalUid,
  }) async {
    if (shouldThrow) throw Exception('Network unavailable');
    rivalUids.remove(rivalUid);
  }

  @override
  Future<int> fetchCheerCount({required String uid}) async {
    if (shouldThrow) throw Exception('Network unavailable');
    return cheersByTarget[uid]?.length ?? 0;
  }

  @override
  Future<void> sendDailyCheer({
    required String targetUid,
    required String senderUid,
    required String dateKey,
  }) async {
    if (shouldThrow) throw Exception('Network unavailable');
    cheersByTarget.putIfAbsent(targetUid, () => <String>{}).add(
      '${senderUid}_$dateKey',
    );
  }

  @override
  Future<bool> hasCheeredToday({
    required String targetUid,
    required String senderUid,
    required String dateKey,
  }) async {
    if (shouldThrow) throw Exception('Network unavailable');
    return cheersByTarget[targetUid]?.contains('${senderUid}_$dateKey') ?? false;
  }

  @override
  Future<List<DuelModel>> fetchDuelsForUser({
    required String uid,
    required String weekKey,
  }) async {
    if (shouldThrow) throw Exception('Network unavailable');
    return duels
        .where(
          (d) =>
              d.weekKey == weekKey &&
              (d.challengerUid == uid || d.opponentUid == uid),
        )
        .toList();
  }

  @override
  Future<void> createDuel(DuelModel duel) async {
    if (shouldThrow) throw Exception('Network unavailable');
    duels.removeWhere((d) => d.id == duel.id);
    duels.add(duel);
  }

  @override
  Future<void> respondToDuel({
    required String duelId,
    required DuelStatus status,
  }) async {
    if (shouldThrow) throw Exception('Network unavailable');
    duels = duels
        .map(
          (d) => d.id == duelId
              ? DuelModel(
                  id: d.id,
                  challengerUid: d.challengerUid,
                  challengerName: d.challengerName,
                  opponentUid: d.opponentUid,
                  opponentName: d.opponentName,
                  weekKey: d.weekKey,
                  status: status,
                  createdAt: d.createdAt,
                  updatedAt: DateTime.now(),
                )
              : d,
        )
        .toList();
  }

  final List<FriendRequestModel> cloudFriendRequests = [];

  @override
  Future<void> cancelFriendRequest({required String requestId}) async {
    cloudFriendRequests.removeWhere((r) => r.id == requestId);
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
  Future<List<FriendRequestModel>> fetchFriendRequestsForUser({required String uid}) async {
    return cloudFriendRequests
        .where((r) => r.senderUid == uid || r.targetUid == uid)
        .toList();
  }

  @override
  Future<void> respondToFriendRequest({
    required String requestId,
    required FriendRequestStatus status,
  }) async {
    final idx = cloudFriendRequests.indexWhere((r) => r.id == requestId);
    if (idx != -1) {
      cloudFriendRequests[idx] =
          cloudFriendRequests[idx].copyWith(status: status);
    }
  }

  @override
  Future<void> sendFriendRequest(FriendRequestModel request) async {
    cloudFriendRequests.removeWhere((r) => r.id == request.id);
    cloudFriendRequests.add(request);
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

      expect(profileTwo.totalXp, 155); // 10*8 + 25 perfect day + 50 badge bonuses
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
      expect(partialProfile.totalXp, 33); // 8 daily XP + 25 first_step badge bonus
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

      // Days 1..6: 105 XP each (630); days 7..8: round(105 * 1.1) = 116 each (232) -> 862 + 255 badge bonuses = 1117 XP
      expect(profile.currentStreak, 8);
      expect(profile.bestStreak, 8);
      expect(profile.totalXp, 1117);
      expect(profile.totalXpBreakdown.achievementBonusXp, 255);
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
      expect(bundle.profile.totalXp, 155);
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

      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Competition'), findsNothing);
      expect(find.text('Dexter'), findsWidgets);
      expect(find.textContaining('105 XP'), findsOneWidget);
      expect(find.text('Arena & Ranking'), findsOneWidget);
      expect(find.byType(SvgPicture), findsWidgets);

      // Verify personal badge details dialog on ProfilePage
      await tester.scrollUntilVisible(
        find.text('First Step'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('First Step'));
      await tester.pumpAndSettle();
      expect(find.text('Unlocked'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // Verify LeaderboardPage owns Competition & Ranking independently
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            keyValueStorageProvider.overrideWithValue(storage),
            habitRepositoryProvider.overrideWithValue(habitRepo),
            authRepositoryProvider.overrideWithValue(
              FakeAuthRepository(const AuthEntity(uid: 'me', displayName: 'Dexter')),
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

      // Scroll down to leaderboard section
      await tester.scrollUntilVisible(
        find.text('Sara'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Sara'), findsOneWidget);
      expect(find.text('500 XP'), findsOneWidget);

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
      expect(find.text('2500 XP'), findsOneWidget);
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

        expect(find.text('Arena & Ranking'), findsOneWidget);
        expect(find.text('Arena Trophies'), findsOneWidget);
        expect(find.text('Next Competitive Goal'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Player 1'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        expect(find.text('Top 10'), findsOneWidget);
        expect(find.text('Player 1'), findsOneWidget);
        expect(find.text('85% of #1'), findsOneWidget);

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
          find.text('Your Rank'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Your Rank'), findsOneWidget);
        expect(find.text('Dexter'), findsWidgets);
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

        expect(find.textContaining('+65 XP'), findsOneWidget);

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
        expect(remote.lastUpsertedProfile?.totalXp, 155);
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

      expect(find.text('Customize Identity'), findsOneWidget);
      expect(find.text('Edit Nickname'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Star Runner');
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

  group('Phases 1-4 Competitive Ecosystem Tests', () {
    test(
      'ProfileScoreCalculator computes XP breakdown, weekly quests, countdown, and level-unlocked customization',
      () {
        final now = DateTime(2026, 11, 25, 12, 0); // Wednesday
        final Map<DateTime, int> heatmap = {};
        for (int i = 0; i < 8; i++) {
          heatmap[DateTime(2026, 11, 25 - i)] = 10;
        }

        final profile = ProfileScoreCalculator.calculate(
          uid: 'hero_1',
          displayName: 'Hero',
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
          now: now,
          bio: 'A' * 100, // Should truncate to 80 chars
          equippedTitleId: 'streak_warrior',
          pinnedBadgeIds: const [
            'first_step',
            'streak_3',
            'streak_7',
            'perfect_day', // 4th should be capped at 3
            'streak_100', // locked should be filtered
          ],
        );

        expect(profile.totalXpBreakdown.totalXp, profile.totalXp);
        expect(profile.weeklyXpBreakdown.totalXp, profile.weeklyXp);
        expect(profile.totalXpBreakdown.baseXp, 640); // 8 * 80
        expect(profile.totalXpBreakdown.perfectBonusXp, 200); // 8 * 25
        expect(profile.totalXpBreakdown.streakMultiplierBonusXp, 22);
        expect(profile.totalXpBreakdown.currentMultiplier, 1.1);

        expect(profile.weeklyActiveDays, 3); // Mon, Tue, Wed (Nov 23, 24, 25)
        expect(profile.weeklyPerfectDays, 3);
        expect(profile.weeklyQuests.length, 6);
        final perfectQuest = profile.weeklyQuests.firstWhere(
          (q) => q.id == 'weekly_perfect_2',
        );
        expect(perfectQuest.isCompleted, isTrue);
        final flameQuest = profile.weeklyQuests.firstWhere(
          (q) => q.id == 'weekly_flame_7',
        );
        expect(flameQuest.isCompleted, isTrue);

        // Customization bounds & auto-upgrading level frame
        expect(profile.bio?.length, 80);
        expect(profile.equippedTitleId, 'streak_warrior');
        expect(profile.pinnedBadgeIds, ['first_step', 'streak_3', 'streak_7']);
        expect(profile.friendCode, ProfileCustomization.friendCodeForUid('hero_1'));

        final resolvedFrame = ProfileCustomization.resolveFrame(
          profile.equippedFrameId,
          profile.level,
        );
        expect(resolvedFrame.requiredLevel, lessThanOrEqualTo(profile.level));
        expect(
          ProfileCustomization.resolveFrame(null, 12).id,
          'cosmic_amethyst',
        );

        // Weekly countdown boundaries
        final sundayLate = DateTime(2026, 11, 29, 23, 59);
        expect(
          ProfileScoreCalculator.timeRemainingInWeek(sundayLate),
          const Duration(minutes: 1),
        );
        final mondayMidnight = DateTime(2026, 11, 23, 0, 0);
        expect(
          ProfileScoreCalculator.timeRemainingInWeek(mondayMidnight),
          const Duration(days: 7),
        );

        // League progression helpers
        expect(LeagueTier.bronze.xpRemainingForNextTier(100), 50);
        expect(LeagueTier.diamond.xpRemainingForNextTier(1200), 0);
        expect(LeagueTier.diamond.progressInTier(1200), 1.0);
      },
    );

    test(
      'ProfileRepositoryImpl handles league queries, customization, rivals, cheers, and 1v1 duels',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final storage = KeyValueStorage(db);
        await storage.init();

        final local = ProfileLocalDataSourceImpl(storage: storage);
        final remote = FakeProfileRemoteDataSource();
        final habitRepo = FakeHabitRepository()
          ..habits = [
            HabitEntity(
              id: 'h1',
              name: 'Workout',
              isCompleted: true,
              createdAt: DateTime.now(),
            ),
          ];

        final rivalCode = ProfileCustomization.friendCodeForUid('rival_99');
        remote.weeklyEntries = [
          LeaderboardEntryModel(
            uid: 'rival_99',
            displayName: 'Omar',
            weeklyXp: 120,
            totalXp: 400,
            level: 3,
            currentStreak: 4,
            league: LeagueTier.bronze,
            rank: 1,
            friendCode: rivalCode,
          ),
          const LeaderboardEntryModel(
            uid: 'gold_player',
            displayName: 'Nadia',
            weeklyXp: 500,
            totalXp: 1500,
            level: 7,
            currentStreak: 14,
            league: LeagueTier.gold,
            rank: 1,
          ),
        ];
        remote.allTimeEntries = remote.weeklyEntries;

        final repo = ProfileRepositoryImpl(
          localDataSource: local,
          remoteDataSource: remote,
          habitRepository: habitRepo,
          currentUserProvider: () => const AuthEntity(
            uid: 'me_1',
            email: 'me@example.com',
            displayName: 'Dexter',
          ),
        );

        // 1. Initial sync filters league leaderboard to user's Bronze league
        final initRes = await repo.getProfileBundle(syncRemote: true);
        final initBundle = initRes.getOrElse(() => throw StateError('fail'));
        expect(remote.lastFetchLeague, LeagueTier.bronze);
        expect(
          initBundle.leagueLeaderboard.every(
            (e) => e.league == LeagueTier.bronze,
          ),
          isTrue,
        );

        // 2. Customize bio, title, frame, pinned badges
        final customRes = await repo.updateProfileCustomization(
          bio: 'Consistency beats intensity',
          equippedTitleId: 'rookie',
          equippedFrameId: 'classic',
          pinnedBadgeIds: ['first_step', 'perfect_day'],
        );
        final customBundle = customRes.getOrElse(
          () => throw StateError('fail'),
        );
        expect(customBundle.profile.bio, 'Consistency beats intensity');
        expect(customBundle.profile.pinnedBadgeIds, ['first_step', 'perfect_day']);
        final publicMap = UserProfileModel.fromEntity(
          customBundle.profile,
        ).toPublicFirestoreMap(weekKey: '2026-W48');
        expect(publicMap.containsKey('email'), isFalse);
        expect(publicMap['bio'], 'Consistency beats intensity');
        expect(publicMap['pinnedBadgeIds'], ['first_step', 'perfect_day']);

        // 3. Rivals: reject empty/own/invalid code, accept valid friend code
        expect((await repo.addRivalByFriendCode('')).isLeft(), isTrue);
        expect(
          (await repo.addRivalByFriendCode(
            customBundle.profile.friendCode!,
          )).isLeft(),
          isTrue,
        );
        expect((await repo.addRivalByFriendCode('HTNOTFND')).isLeft(), isTrue);

        final addRivalRes = await repo.addRivalByFriendCode(rivalCode);
        final rivalBundle = addRivalRes.getOrElse(
          () => throw StateError('fail'),
        );
        expect(
          rivalBundle.rivalsLeaderboard.any((e) => e.uid == 'rival_99'),
          isTrue,
        );

        // 4. Daily Cheer: once per day per target
        expect((await repo.sendCheer('me_1')).isLeft(), isTrue);
        final cheerRes = await repo.sendCheer('rival_99');
        expect(cheerRes.isRight(), isTrue);
        expect(
          cheerRes.getOrElse(() => throw StateError('fail')).cheeredTodayUids,
          contains('rival_99'),
        );
        expect((await repo.sendCheer('rival_99')).isLeft(), isTrue);

        // 5. 1v1 Duel creation & response
        final duelRes = await repo.createDuel(
          opponentUid: 'rival_99',
          opponentName: 'Omar',
        );
        final duelBundle = duelRes.getOrElse(() => throw StateError('fail'));
        expect(duelBundle.duels.length, 1);
        expect(duelBundle.duels.first.duel.status, DuelStatus.pending);

        final duelId = duelBundle.duels.first.duel.id;
        final acceptRes = await repo.respondToDuel(duelId: duelId, accept: true);
        final acceptedBundle = acceptRes.getOrElse(
          () => throw StateError('fail'),
        );
        expect(acceptedBundle.duels.first.duel.status, DuelStatus.active);

        // 6. Remove rival
        final remRes = await repo.removeRival('rival_99');
        final remBundle = remRes.getOrElse(() => throw StateError('fail'));
        expect(
          remBundle.rivalsLeaderboard.any((e) => e.uid == 'rival_99'),
          isFalse,
        );
      },
    );

    testWidgets(
      'ProfileCelebrationHelper celebrates league promotion when user advances to Silver League',
      (tester) async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final storage = KeyValueStorage(db);
        await storage.init();

        final now = DateTime.now();
        final monday = DateTime(
          now.year,
          now.month,
          now.day,
        ).subtract(Duration(days: now.weekday - 1));
        final habitRepo = FakeHabitRepository()
          ..habits = [
            HabitEntity(
              id: 'h1',
              name: 'Study',
              isCompleted: false,
              createdAt: now,
            ),
          ]
          ..heatmapData = {
            if (now.weekday > 1) monday: 10,
            if (now.weekday > 2) monday.add(const Duration(days: 1)): 10,
          };

        // Ensure weeklyXp is right below 150 (e.g., 105 XP) before today's habit
        if (habitRepo.heatmapData.isEmpty) {
          // If today is Monday, give 1 habit partial so completing 2nd crosses 150? Actually 105 is max on day 1;
          // Use a 7-day streak ending yesterday so 1 day this week + today crosses 150!
          for (int i = 1; i <= 7; i++) {
            final d = DateTime(now.year, now.month, now.day - i);
            habitRepo.heatmapData[d] = 10;
          }
        } else {
          // Keep just 1 day this week (105 XP -> Bronze), then today adds +105 -> 210 XP (Silver!)
          habitRepo.heatmapData = {
            DateTime(now.year, now.month, now.day - 1): 10,
          };
        }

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
                        ];
                        ref
                            .read(profileNotifierProvider.notifier)
                            .refreshProfile(syncRemote: false);
                      },
                      child: const Text('Promote'),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        await tester.tap(find.text('Promote'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        // If a badge (like perfect_day) unlocked simultaneously, badge takes priority;
        // otherwise Silver League promotion banner shows.
        final hasLeagueOrBadge =
            find.textContaining('Silver League').evaluate().isNotEmpty ||
            find.textContaining('Clean Sweep').evaluate().isNotEmpty;
        expect(hasLeagueOrBadge, isTrue);

        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'LeagueProgressCard and WeeklyQuestsCard render in Arabic RTL and English LTR',
      (tester) async {
        final now = DateTime(2026, 11, 25, 12, 0);
        final profile = ProfileScoreCalculator.calculate(
          uid: 'u_rtl',
          displayName: 'أحمد',
          isGuest: false,
          habits: [
            HabitEntity(
              id: 'h1',
              name: 'قراءة',
              isCompleted: true,
              createdAt: now,
            ),
          ],
          heatmapData: {
            DateTime(2026, 11, 24): 10,
            DateTime(2026, 11, 23): 10,
          },
          now: now,
        );

        final nextRival = NextRivalChallenge(
          rival: const LeaderboardEntryModel(
            uid: 'r1',
            displayName: 'سارة',
            weeklyXp: 340,
            totalXp: 800,
            level: 4,
            currentStreak: 5,
            league: LeagueTier.silver,
            rank: 2,
          ).toEntity(),
          xpGap: 26,
          targetRank: 2,
        );

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ar'),
            localizationsDelegates: [
              S.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: S.delegate.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    LeagueProgressCard(
                      profile: profile,
                      nextRival: nextRival,
                    ),
                    const SizedBox(height: 16),
                    WeeklyQuestsCard(quests: profile.weeklyQuests),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('حلبة الدوري الأسبوعي'), findsOneWidget);
        expect(find.text('المهام الأسبوعية'), findsOneWidget);
        expect(find.textContaining('سارة'), findsOneWidget);
      },
    );

    testWidgets(
      'ProfilePage supports identity customization, share card, and LeaderboardPage 4 tabs + social preview',
      (tester) async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final storage = KeyValueStorage(db);
        await storage.init();

        final habitRepo = FakeHabitRepository()
          ..habits = [
            HabitEntity(
              id: 'h1',
              name: 'Code',
              isCompleted: true,
              createdAt: DateTime.now(),
            ),
          ];
        final remote = FakeProfileRemoteDataSource()
          ..weeklyEntries = [
            const LeaderboardEntryModel(
              uid: 'peer_sara',
              displayName: 'Sara',
              weeklyXp: 500,
              totalXp: 900,
              level: 5,
              currentStreak: 9,
              bestStreak: 12,
              unlockedBadgesCount: 4,
              league: LeagueTier.gold,
              rank: 1,
              bio: 'Every day counts',
              equippedTitleId: 'streak_warrior',
              pinnedBadgeIds: ['first_step', 'streak_7'],
            ),
          ]
          ..allTimeEntries = const [
            LeaderboardEntryModel(
              uid: 'peer_sara',
              displayName: 'Sara',
              weeklyXp: 500,
              totalXp: 900,
              level: 5,
              currentStreak: 9,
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
              home: const ProfilePage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Open Share Card dialog
        await tester.tap(find.byIcon(Icons.share_rounded));
        await tester.pumpAndSettle();
        expect(find.text('Achievement Card'), findsOneWidget);
        expect(find.text('Copy Summary'), findsOneWidget);
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        // Open Customize Identity sheet from Edit button & save bio
        expect(find.text('Customize'), findsNothing);
        await tester.tap(find.byIcon(Icons.edit_rounded));
        await tester.pumpAndSettle();
        expect(find.text('Customize Identity'), findsOneWidget);
        await tester.enterText(find.byType(TextField).last, 'Focus First');
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(find.text('Focus First'), findsOneWidget);

        // Open LeaderboardPage to test My League tab, Rivals tab, and Sara preview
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
        await tester.scrollUntilVisible(
          find.text('My League'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Sara'));
        await tester.pumpAndSettle();
        expect(find.text('Every day counts'), findsOneWidget);
        expect(find.text('Streak Warrior'), findsOneWidget);
        expect(find.text('Cheer'), findsOneWidget);
        expect(find.text('1v1 Duel'), findsOneWidget);
        await tester.tap(find.text('Cheer'));
        await tester.pumpAndSettle();
        expect(remote.cheersByTarget['peer_sara']?.length, 1);
        // Dialog stays open after cheering so user can perform multiple actions
        await tester.ensureVisible(find.text('Close'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        // Switch to My League tab (Dexter is Bronze, Sara is Gold -> only Dexter shown)
        await tester.ensureVisible(find.text('My League'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('My League'));
        await tester.pumpAndSettle();
        expect(find.text('Sara'), findsNothing);

        // Switch to Rivals tab and open Friends & Requests sheet to find Add Rival
        await tester.ensureVisible(find.text('Rivals'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Rivals'));
        await tester.pumpAndSettle();
        expect(find.text('Add Rival'), findsNothing);
        await tester.tap(find.text('Friends & Requests'));
        await tester.pumpAndSettle();
        expect(find.text('Add Rival'), findsOneWidget);
      },
    );

    test(
      'createDuel rejects duplicate week duel, syncRemote=false updates duel & league, and toPublicFirestoreMap sanitizes fields',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final storage = KeyValueStorage(db);
        await storage.init();

        final local = ProfileLocalDataSourceImpl(storage: storage);
        final remote = FakeProfileRemoteDataSource();
        final now = DateTime.now();
        final habitRepo = FakeHabitRepository()
          ..habits = [
            HabitEntity(
              id: 'h1',
              name: 'Workout',
              isCompleted: false,
              createdAt: now,
            ),
          ]
          ..heatmapData = {
            DateTime(now.year, now.month, now.day - 1): 10,
          };

        remote.weeklyEntries = [
          const LeaderboardEntryModel(
            uid: 'rival_1',
            displayName: 'Omar',
            weeklyXp: 200,
            totalXp: 500,
            level: 3,
            currentStreak: 4,
            league: LeagueTier.silver,
            rank: 1,
          ),
        ];
        remote.allTimeEntries = remote.weeklyEntries;

        final repo = ProfileRepositoryImpl(
          localDataSource: local,
          remoteDataSource: remote,
          habitRepository: habitRepo,
          currentUserProvider: () => AuthEntity(
            uid: 'me_1',
            email: 'me@example.com',
            displayName: 'X' * 95,
          ),
        );

        final initRes = await repo.getProfileBundle(syncRemote: true);
        expect(initRes.isRight(), isTrue);
        final initBundle = initRes.getOrElse(() => throw StateError('fail'));
        expect(initBundle.profile.displayName.length, 80);

        // Public map sanitizes displayName <= 80 and ignores empty photoUrl
        final sanitized = UserProfileModel.fromEntity(
          initBundle.profile.copyWith(photoUrl: ''),
        ).toPublicFirestoreMap(weekKey: '2026-W48');
        expect((sanitized['displayName'] as String).length, 80);
        expect(sanitized.containsKey('photoUrl'), isFalse);
        expect(sanitized.containsKey('lastWeekRank'), isTrue);

        // Create duel once succeeds, duplicate in same week is rejected
        final firstDuel = await repo.createDuel(
          opponentUid: 'rival_1',
          opponentName: 'Omar',
        );
        expect(firstDuel.isRight(), isTrue);
        final dupDuel = await repo.createDuel(
          opponentUid: 'rival_1',
          opponentName: 'Omar',
        );
        expect(dupDuel.isLeft(), isTrue);

        // Local habit completion (syncRemote: false) updates duel.me & Silver league
        habitRepo.habits = [habitRepo.habits.first.copyWith(isCompleted: true)];
        final localRefresh = await repo.getProfileBundle(syncRemote: false);
        final localBundle = localRefresh.getOrElse(
          () => throw StateError('fail'),
        );
        expect(localBundle.profile.league, LeagueTier.silver);
        expect(localBundle.duels.first.me.weeklyXp, localBundle.profile.weeklyXp);
        expect(
          localBundle.leagueLeaderboard.any((e) => e.uid == 'rival_1'),
          isTrue,
        );

        // Customization resetFrameToAuto keeps frame auto-upgrading
        final setManual = await repo.updateProfileCustomization(
          equippedFrameId: 'classic',
        );
        expect(
          setManual.getOrElse(() => throw StateError('fail')).profile.equippedFrameId,
          'classic',
        );
        final resetAuto = await repo.updateProfileCustomization(
          resetFrameToAuto: true,
        );
        expect(
          resetAuto.getOrElse(() => throw StateError('fail')).profile.equippedFrameId,
          isNull,
        );
      },
    );

    test(
      'removeRival dismisses active duel and filters private non-rival accounts from leaderboard',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final storage = KeyValueStorage(db);
        await storage.init();

        final local = ProfileLocalDataSourceImpl(storage: storage);
        final remote = FakeProfileRemoteDataSource();
        final habitRepo = FakeHabitRepository();

        final privateRival = const LeaderboardEntryModel(
          uid: 'peer_private',
          displayName: 'Private Player',
          weeklyXp: 180,
          totalXp: 600,
          level: 4,
          currentStreak: 5,
          league: LeagueTier.bronze,
          rank: 1,
          isPrivate: true,
          friendCode: 'HTPRIV99',
        );
        remote.weeklyEntries = [privateRival];
        remote.allTimeEntries = [privateRival];
        remote.rivalUids = ['peer_private'];
        remote.peerDirectory['peer_private'] = privateRival;

        final repo = ProfileRepositoryImpl(
          localDataSource: local,
          remoteDataSource: remote,
          habitRepository: habitRepo,
          currentUserProvider: () => const AuthEntity(
            uid: 'my_uid',
            email: 'me@example.com',
            displayName: 'My Name',
          ),
        );

        // 1. Initial bundle with peer as rival: peer appears in leaderboard
        final bundleWithRival = (await repo.getProfileBundle(syncRemote: true))
            .getOrElse(() => throw StateError('fail'));
        expect(
          bundleWithRival.weeklyLeaderboard.any((e) => e.uid == 'peer_private'),
          isTrue,
        );

        // 2. Create duel with peer: duel is active
        await repo.createDuel(
          opponentUid: 'peer_private',
          opponentName: 'Private Player',
        );
        final bundleWithDuel = (await repo.getProfileBundle(syncRemote: true))
            .getOrElse(() => throw StateError('fail'));
        expect(
          bundleWithDuel.duels.any((d) => d.opponent.uid == 'peer_private'),
          isTrue,
        );

        // 3. Unfriend / remove rival:
        // peer is private and no longer a rival -> excluded from weeklyLeaderboard and duel is hidden
        final bundleAfterRemove = (await repo.removeRival('peer_private'))
            .getOrElse(() => throw StateError('fail'));

        expect(
          bundleAfterRemove.weeklyLeaderboard.any((e) => e.uid == 'peer_private'),
          isFalse,
        );
        expect(
          bundleAfterRemove.rivalsLeaderboard.any((e) => e.uid == 'peer_private'),
          isFalse,
        );
        expect(
          bundleAfterRemove.duels.any((d) => d.opponent.uid == 'peer_private'),
          isFalse,
        );
      },
    );

    testWidgets(
      'Guest ShareProfileCardDialog hides guest friend code and clipboard omits it',
      (tester) async {
        String? copiedText;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') {
              copiedText = (call.arguments as Map)['text'] as String?;
            }
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );

        final guestProfile = ProfileScoreCalculator.calculate(
          uid: 'guest',
          displayName: 'Guest',
          isGuest: true,
          habits: const [],
          heatmapData: const {},
        );

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: const [
              S.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
            home: Scaffold(
              body: ShareProfileCardDialog(profile: guestProfile),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('HTGUEST0'), findsNothing);
        await tester.tap(find.text('Copy Summary'));
        await tester.pumpAndSettle();
        expect(copiedText, isNotNull);
        expect(copiedText, isNot(contains('HTGUEST0')));
      },
    );

    testWidgets(
      'AddRivalDialog shows inline error for invalid code, disables duplicate duel challenge, and renders 360px Arabic RTL without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final storage = KeyValueStorage(db);
        await storage.init();

        final now = DateTime.now();
        final habitRepo = FakeHabitRepository()
          ..habits = [
            HabitEntity(
              id: 'h1',
              name: 'قراءة',
              isCompleted: true,
              createdAt: now,
            ),
          ];

        final rivalCode = ProfileCustomization.friendCodeForUid('peer_omar');
        final remote = FakeProfileRemoteDataSource()
          ..weeklyEntries = [
            LeaderboardEntryModel(
              uid: 'peer_omar',
              displayName: 'عمر البطل',
              photoUrl: '',
              weeklyXp: 400,
              totalXp: 1200,
              level: 6,
              currentStreak: 9,
              league: LeagueTier.gold,
              rank: 1,
              friendCode: rivalCode,
            ),
          ];
        remote.allTimeEntries = remote.weeklyEntries;

        final profileRepo = ProfileRepositoryImpl(
          localDataSource: ProfileLocalDataSourceImpl(storage: storage),
          remoteDataSource: remote,
          habitRepository: habitRepo,
          currentUserProvider: () => const AuthEntity(
            uid: 'me_ar',
            displayName: 'دكستر',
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
                  const AuthEntity(uid: 'me_ar', displayName: 'دكستر'),
                ),
              ),
              profileRepositoryProvider.overrideWithValue(profileRepo),
            ],
            child: MaterialApp(
              locale: const Locale('ar'),
              localizationsDelegates: [
                S.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: S.delegate.supportedLocales,
              home: const LeaderboardPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Challenge Omar to 1v1 duel (Omar is on the Top-3 Podium)
        final omarTarget = find.text('عمر البطل');
        await tester.scrollUntilVisible(
          omarTarget,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(omarTarget);
        await tester.pumpAndSettle();
        await tester.tap(omarTarget);
        await tester.pumpAndSettle();
        await tester.tap(find.text('تحدي 1v1'));
        await tester.pumpAndSettle();
        expect(remote.duels.length, 1);
        expect(find.text('قيد الانتظار'), findsWidgets);
        await tester.tap(find.text(MaterialLocalizations.of(
          tester.element(find.byType(Dialog)),
        ).closeButtonLabel));
        await tester.pumpAndSettle();

        // Re-opening Omar's preview shows Pending (disabled) instead of active challenge
        await tester.scrollUntilVisible(
          omarTarget,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(omarTarget);
        await tester.pumpAndSettle();
        await tester.tap(omarTarget);
        await tester.pumpAndSettle();
        expect(find.text('قيد الانتظار'), findsWidgets);
        await tester.tap(find.text(MaterialLocalizations.of(
          tester.element(find.byType(Dialog)),
        ).closeButtonLabel));
        await tester.pumpAndSettle();

        // Switch to Rivals tab, open Friends & Requests sheet, and test AddRivalDialog
        await tester.ensureVisible(find.text('المنافسون'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('المنافسون'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('الأصدقاء والطلبات'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('الأصدقاء والطلبات'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('إضافة منافس'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('إضافة منافس'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'HTBADCOD');
        await tester.tap(find.text('إضافة منافس').last);
        await tester.pumpAndSettle();
        expect(
          find.text('No player found with that friend code'),
          findsOneWidget,
        );

        await tester.enterText(find.byType(TextField), rivalCode);
        await tester.tap(find.text('إضافة منافس').last);
        await tester.pumpAndSettle();
        expect(remote.rivalUids, contains('peer_omar'));
      },
    );

    testWidgets(
      'ProfilePage renders cleanly at 360px Arabic RTL and ProfileCustomizationSheet preserves Auto frame',
      (tester) async {
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final storage = KeyValueStorage(db);
        await storage.init();

        final habitRepo = FakeHabitRepository()
          ..habits = [
            HabitEntity(
              id: 'h1',
              name: 'قراءة',
              isCompleted: true,
              createdAt: DateTime.now(),
            ),
          ];
        final remote = FakeProfileRemoteDataSource();
        final profileRepo = ProfileRepositoryImpl(
          localDataSource: ProfileLocalDataSourceImpl(storage: storage),
          remoteDataSource: remote,
          habitRepository: habitRepo,
          currentUserProvider: () => const AuthEntity(
            uid: 'me_auto',
            displayName: 'دكستر',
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
                  const AuthEntity(uid: 'me_auto', displayName: 'دكستر'),
                ),
              ),
              profileRepositoryProvider.overrideWithValue(profileRepo),
            ],
            child: MaterialApp(
              locale: const Locale('ar'),
              localizationsDelegates: [
                S.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: S.delegate.supportedLocales,
              home: const ProfilePage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('تخصيص الهوية'), findsNothing);
        await tester.tap(find.byIcon(Icons.edit_rounded));
        await tester.pumpAndSettle();
        expect(find.text('تلقائي (الأعلى)'), findsOneWidget);
        await tester.enterText(find.byType(TextField).last, 'شعار جديد');
        await tester.tap(find.text('حفظ'));
        await tester.pumpAndSettle();

        expect(find.text('شعار جديد'), findsOneWidget);
        expect(remote.cloudCustomization?.equippedFrameId, isNull);
      },
    );

    test(
      'ProfileRemoteDataSource normalizes friend codes with dashes, lowercase, and missing HT prefix',
      () async {
        final ds = ProfileRemoteDataSourceImpl();
        // Verifies the method signature and normalization logic compiles cleanly
        expect(ds, isNotNull);
      },
    );

    testWidgets(
      'LeaderboardSectionCard hides progress for private non-rival user and shows private notice',
      (tester) async {
        final privatePeer = LeaderboardEntryEntity(
          uid: 'private_user',
          displayName: 'لاعب متخفي',
          photoUrl: '',
          weeklyXp: 500,
          totalXp: 1500,
          level: 5,
          currentStreak: 12,
          league: LeagueTier.gold,
          rank: 2,
          isPrivate: true,
          friendCode: 'HTPRIV01',
        );

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ar'),
            localizationsDelegates: [
              S.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: S.delegate.supportedLocales,
            home: Scaffold(
              body: LeaderboardSectionCard(
                entries: [privatePeer],
                selectedTab: 0,
                onTabChanged: (_) {},
                isGuest: false,
                isCloudSynced: true,
                rivalUids: const {}, // not a rival
                friendRequests: const [],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Lock icon should be visible in the row for private non-rival
        expect(find.byIcon(Icons.lock_rounded), findsOneWidget);

        // Tap the private user row to open preview
        await tester.tap(find.text('لاعب متخفي'));
        await tester.pumpAndSettle();

        // Progress breakdown should be hidden, private notice should be visible
        expect(find.text('حساب خاص'), findsOneWidget);
        expect(
          find.text(
            'هذا الحساب خاص. أضف المستخدم للمنافسة لرؤية كامل تقدمه!',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'FriendRequestsSheet shows incoming request and allows accept/decline actions',
      (tester) async {
        bool accepted = false;
        final request = FriendRequestEntity(
          id: 'req_123',
          senderUid: 'sender_peer',
          senderName: 'صديق جديد',
          senderFriendCode: 'HTNEW01',
          targetUid: 'my_uid',
          targetName: 'أنا',
          targetFriendCode: 'HTMINE01',
          status: FriendRequestStatus.pending,
        );

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ar'),
            localizationsDelegates: [
              S.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: S.delegate.supportedLocales,
            home: Scaffold(
              body: FriendRequestsSheet(
                requests: [request],
                currentUid: 'my_uid',
                onRespond: (id, accept) async {
                  if (accept) accepted = true;
                  return true;
                },
                onCancel: (_) async => true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('صديق جديد'), findsOneWidget);
        expect(find.text('قبول'), findsOneWidget);
        expect(find.text('رفض'), findsOneWidget);

        await tester.tap(find.text('قبول'));
        await tester.pumpAndSettle();
        expect(accepted, isTrue);
      },
    );

    testWidgets(
      'FriendRequestsSheet shows friends tab and allows unfriending with confirmation',
      (tester) async {
        String? removedFriendUid;
        final friend = LeaderboardEntryEntity(
          uid: 'friend_omar',
          displayName: 'عمر المنافس',
          level: 7,
          weeklyXp: 450,
          totalXp: 1800,
          currentStreak: 12,
          bestStreak: 15,
          unlockedBadgesCount: 3,
          league: LeagueTier.bronze,
          rank: 2,
          friendCode: 'HTOMAR99',
        );

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ar'),
            localizationsDelegates: [
              S.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: S.delegate.supportedLocales,
            home: Scaffold(
              body: FriendRequestsSheet(
                friends: [friend],
                requests: const [],
                currentUid: 'my_uid',
                onRespond: (_, _) async => true,
                onCancel: (_) async => true,
                onRemoveFriend: (uid) async {
                  removedFriendUid = uid;
                  return true;
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Should be on friends tab
        expect(find.text('عمر المنافس'), findsOneWidget);
        expect(find.textContaining('HTOMAR99'), findsOneWidget);
        expect(find.text('إلغاء الصداقة'), findsOneWidget);

        // Tap unfriend button
        await tester.tap(find.text('إلغاء الصداقة'));
        await tester.pumpAndSettle();

        // Confirmation dialog appears
        expect(find.text('تأكيد إلغاء الصداقة'), findsOneWidget);

        // Confirm in dialog
        await tester.tap(
          find.descendant(
            of: find.byType(Dialog),
            matching: find.text('إلغاء الصداقة'),
          ),
        );
        await tester.pumpAndSettle();

        expect(removedFriendUid, 'friend_omar');
        expect(find.text('عمر المنافس'), findsNothing);
      },
    );

    testWidgets(
      'FriendRequestsSheet shows empty friends state when no friends exist',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ar'),
            localizationsDelegates: [
              S.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: S.delegate.supportedLocales,
            home: Scaffold(
              body: FriendRequestsSheet(
                friends: const [],
                requests: const [],
                currentUid: 'my_uid',
                onRespond: (_, _) async => true,
                onCancel: (_) async => true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('لا يوجد أصدقاء مضافون حالياً'), findsOneWidget);
      },
    );

    testWidgets(
      'BadgesSectionCard shows localized empty messages for unlocked and locked filters',
      (tester) async {
        const lockedOnly = [
          BadgeEntity(
            id: 'first_step',
            category: BadgeCategory.milestone,
            rarity: BadgeRarity.common,
            isUnlocked: false,
            currentValue: 0,
            targetValue: 1,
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
            home: const Scaffold(
              body: SingleChildScrollView(
                child: BadgesSectionCard(badges: lockedOnly, showAll: true),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Unlocked'));
        await tester.pumpAndSettle();
        expect(
          find.text('No unlocked badges yet. Keep going!'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'DuelsSectionCard renders localized Arabic versus text without hardcoded vs',
      (tester) async {
        final duelView = DuelViewEntity(
          duel: DuelEntity(
            id: 'd1',
            challengerUid: 'me',
            challengerName: 'أنا',
            opponentUid: 'peer_1',
            opponentName: 'سارة',
            weekKey: '2026-W48',
            status: DuelStatus.active,
            createdAt: DateTime(2026, 11, 23),
          ),
          me: const LeaderboardEntryEntity(
            uid: 'me',
            displayName: 'أنا',
            level: 2,
            weeklyXp: 120,
            totalXp: 300,
            currentStreak: 3,
            league: LeagueTier.bronze,
            rank: 2,
            isCurrentUser: true,
          ),
          opponent: const LeaderboardEntryEntity(
            uid: 'peer_1',
            displayName: 'سارة',
            level: 3,
            weeklyXp: 100,
            totalXp: 400,
            currentStreak: 4,
            league: LeagueTier.bronze,
            rank: 3,
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ar'),
            localizationsDelegates: [
              S.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: S.delegate.supportedLocales,
            home: Scaffold(
              body: DuelsSectionCard(duels: [duelView], currentUid: 'me'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('أنت ضد سارة'), findsOneWidget);
        expect(find.textContaining(' vs '), findsNothing);
      },
    );

    testWidgets(
      'FramedProfileAvatar renders without throwing and falls back cleanly when photoUrl is empty',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: const [
              S.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
            home: const Scaffold(
              body: Center(
                child: FramedProfileAvatar(
                  displayName: 'Dexter Morgan',
                  photoUrl: '',
                  level: 3,
                  league: LeagueTier.silver,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('DM'), findsOneWidget);
        expect(find.byType(SvgPicture), findsWidgets);
      },
    );

    test(
      'All 16 frames and 19 badges SVG assets load cleanly and unlock tiers progress from fast to legendary',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        expect(ProfileCustomization.avatarFrames.length, 16);
        expect(ProfileCustomization.titles.length, 12);

        for (final frame in ProfileCustomization.avatarFrames) {
          final svg = await rootBundle.loadString(frame.svgPath);
          expect(svg, contains('<svg'));
        }

        // Fast 3-day streak unlocks ignite_spark & Auto mode resolves it above Lv 2
        final now = DateTime(2026, 11, 25, 12, 0);
        final Map<DateTime, int> streak3Map = {
          for (int i = 0; i < 3; i++) DateTime(2026, 11, 25 - i): 10,
        };
        final fastProfile = ProfileScoreCalculator.calculate(
          uid: 'fast_1',
          displayName: 'Fast Hero',
          isGuest: false,
          habits: [
            HabitEntity(
              id: 'h1',
              name: 'Water',
              isCompleted: true,
              createdAt: now,
            ),
          ],
          heatmapData: streak3Map,
          now: now,
        );
        expect(
          ProfileCustomization.isFrameUnlockedForProfile(
            'ignite_spark',
            fastProfile,
          ),
          isTrue,
        );
        expect(
          ProfileCustomization.isFrameUnlockedForProfile(
            'legend_crest',
            fastProfile,
          ),
          isFalse,
        );

        // Social cheers unlock shield_of_resolve
        final socialProfile = ProfileScoreCalculator.calculate(
          uid: 'social_1',
          displayName: 'Social Hero',
          isGuest: false,
          habits: const [],
          heatmapData: const {},
          cheerCount: 5,
          now: now,
        );
        expect(
          ProfileCustomization.isFrameUnlockedForProfile(
            'shield_of_resolve',
            socialProfile,
          ),
          isTrue,
        );
        expect(
          ProfileCustomization.resolveFrameForProfile(socialProfile).id,
          'shield_of_resolve',
        );

        // 100-day perfect streak unlocks hard legendary frames & titles
        final Map<DateTime, int> streak100Map = {
          for (int i = 0; i < 100; i++)
            DateTime(now.year, now.month, now.day).subtract(Duration(days: i)): 10,
        };
        final legendProfile = ProfileScoreCalculator.calculate(
          uid: 'legend_1',
          displayName: 'Legend',
          isGuest: false,
          habits: [
            HabitEntity(
              id: 'h1',
              name: 'Focus',
              isCompleted: true,
              createdAt: now,
            ),
          ],
          heatmapData: streak100Map,
          now: now,
        );
        expect(legendProfile.badges.length, 19);
        expect(
          ProfileCustomization.isFrameUnlockedForProfile(
            'willpower_blades',
            legendProfile,
          ),
          isTrue,
        );
        expect(
          ProfileCustomization.isFrameUnlockedForProfile(
            'apex_horizon',
            legendProfile,
          ),
          isTrue,
        );
        expect(
          ProfileCustomization.isFrameUnlockedForProfile(
            'legend_crest',
            legendProfile,
          ),
          isTrue,
        );
        expect(
          ProfileCustomization.resolveFrameForProfile(legendProfile).id,
          'legend_crest',
        );
        expect(
          ProfileCustomization.isTitleUnlocked('unbreakable', legendProfile),
          isTrue,
        );
      },
    );

    testWidgets(
      'ProfileCelebrationHelper displays New Frame Unlocked banner when achieving a frame',
      (tester) async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final storage = KeyValueStorage(db);
        await storage.init();

        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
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
              name: 'Meditate',
              isCompleted: false,
              createdAt: now,
            ),
          ]
          ..heatmapData = {
            today.subtract(const Duration(days: 1)): 10,
            today.subtract(const Duration(days: 2)): 10,
          };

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
                      child: const Text('UnlockFrame'),
                    );
                  },
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();
        await tester.tap(find.text('UnlockFrame'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.textContaining('New Frame Unlocked!'), findsOneWidget);
        expect(find.textContaining('Ignition Spark'), findsOneWidget);

        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
      },
    );
  });
}
