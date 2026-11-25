import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/error/network_error_handler.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/auth/domain/entities/auth_entity.dart';
import 'package:habit_tracker/features/home/domain/entities/habit_entity.dart';
import 'package:habit_tracker/features/home/domain/repositories/habit_repository.dart';
import '../../domain/entities/leaderboard_entry_entity.dart';
import '../../domain/entities/profile_bundle_entity.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_local_datasource.dart';
import '../datasources/profile_remote_datasource.dart';
import '../datasources/profile_score_calculator.dart';
import '../models/user_profile_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileLocalDataSource localDataSource;
  final ProfileRemoteDataSource remoteDataSource;
  final HabitRepository habitRepository;
  final AuthEntity? Function() currentUserProvider;

  ProfileRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.habitRepository,
    required this.currentUserProvider,
  });

  @override
  ProfileBundleEntity? getCachedProfileBundle() {
    return localDataSource.getCachedProfileBundle()?.toEntity();
  }

  @override
  Future<Either<Failure, ProfileBundleEntity>> getProfileBundle({
    bool syncRemote = true,
  }) {
    return NetworkErrorHandler.guard(() async {
      final cached = localDataSource.getCachedProfileBundle()?.toEntity();
      final user = currentUserProvider();
      final bool isGuest = user == null;

      final results = await Future.wait([
        habitRepository.getHabits(),
        habitRepository.getHeatmapData(),
      ]);

      final habitsEither = results[0] as Either<Failure, List<HabitEntity>>;
      final heatmapEither = results[1] as Either<Failure, Map<DateTime, int>>;

      final habits = habitsEither.fold((_) => <HabitEntity>[], (list) => list);
      final heatmap = heatmapEither.fold(
        (_) => <DateTime, int>{},
        (map) => map,
      );

      final now = DateTime.now();
      final weekKey = ProfileScoreCalculator.weekKeyFor(now);

      UserProfileEntity profile = ProfileScoreCalculator.calculate(
        uid: user?.uid ?? 'guest',
        displayName: _resolveDisplayName(user),
        email: user?.email,
        photoUrl: user?.photoUrl,
        isGuest: isGuest,
        habits: habits,
        heatmapData: heatmap,
        previousBadges: cached?.profile.badges ?? const [],
        previousStreakMilestones: cached?.profile.streakMilestones ?? const [],
        now: now,
        lastSyncedAt: cached?.profile.lastSyncedAt,
      );

      List<LeaderboardEntryEntity> weeklyLeaderboard =
          cached?.weeklyLeaderboard ?? const [];
      List<LeaderboardEntryEntity> allTimeLeaderboard =
          cached?.allTimeLeaderboard ?? const [];
      bool isCloudSynced = false;

      if (!isGuest && syncRemote) {
        try {
          final profileModel = UserProfileModel.fromEntity(profile);
          await remoteDataSource.upsertPublicProfile(
            profileModel,
            weekKey: weekKey,
          );

          final boardResults = await Future.wait([
            remoteDataSource.fetchLeaderboard(
              weekly: true,
              weekKey: weekKey,
              currentUid: profile.uid,
            ),
            remoteDataSource.fetchLeaderboard(
              weekly: false,
              weekKey: weekKey,
              currentUid: profile.uid,
            ),
          ]);

          weeklyLeaderboard = boardResults[0]
              .map((e) => e.toEntity())
              .toList();
          allTimeLeaderboard = boardResults[1]
              .map((e) => e.toEntity())
              .toList();
          isCloudSynced = true;
          profile = profile.copyWith(lastSyncedAt: now);
        } catch (e, stack) {
          AppLogger.warning(
            'Cloud profile sync failed, using local profile & fallback board: $e',
            tag: 'ProfileRepositoryImpl',
            error: e,
            stackTrace: stack,
          );
        }
      }

      // Ensure current user always appears accurately in local/fallback leaderboards
      weeklyLeaderboard = _withCurrentUserFallback(
        board: weeklyLeaderboard,
        profile: profile,
        weekly: true,
      );
      allTimeLeaderboard = _withCurrentUserFallback(
        board: allTimeLeaderboard,
        profile: profile,
        weekly: false,
      );

      final weeklyRank = _findUserRank(weeklyLeaderboard, profile.uid);
      final globalRank = _findUserRank(allTimeLeaderboard, profile.uid);

      profile = profile.copyWith(
        weeklyRank: weeklyRank,
        globalRank: globalRank,
      );

      final bundle = ProfileBundleEntity(
        profile: profile,
        weeklyLeaderboard: weeklyLeaderboard,
        allTimeLeaderboard: allTimeLeaderboard,
        isCloudSynced: isCloudSynced,
      );

      await localDataSource.cacheProfileBundle(
        ProfileBundleModel.fromEntity(bundle),
      );

      return bundle;
    });
  }

  @override
  Future<Either<Failure, List<LeaderboardEntryEntity>>> getLeaderboard({
    bool weekly = true,
    int limit = 30,
  }) {
    return NetworkErrorHandler.guard(() async {
      final user = currentUserProvider();
      final weekKey = ProfileScoreCalculator.weekKeyFor(DateTime.now());
      final models = await remoteDataSource.fetchLeaderboard(
        weekly: weekly,
        weekKey: weekKey,
        limit: limit,
        currentUid: user?.uid,
      );
      return models.map((e) => e.toEntity()).toList();
    });
  }

  String _resolveDisplayName(AuthEntity? user) {
    if (user == null) return 'Guest';
    final name = user.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final email = user.email?.trim();
    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }
    return 'Habit Hero';
  }

  int? _findUserRank(List<LeaderboardEntryEntity> board, String uid) {
    final idx = board.indexWhere((e) => e.uid == uid);
    return idx >= 0 ? board[idx].rank : null;
  }

  List<LeaderboardEntryEntity> _withCurrentUserFallback({
    required List<LeaderboardEntryEntity> board,
    required UserProfileEntity profile,
    required bool weekly,
  }) {
    final updated = board
        .where((e) => e.uid != profile.uid)
        .map((e) => e.copyWith(isCurrentUser: false))
        .toList();

    updated.add(
      LeaderboardEntryEntity(
        uid: profile.uid,
        displayName: profile.displayName,
        photoUrl: profile.photoUrl,
        weeklyXp: profile.weeklyXp,
        totalXp: profile.totalXp,
        level: profile.level,
        currentStreak: profile.currentStreak,
        bestStreak: profile.bestStreak,
        unlockedBadgesCount: profile.unlockedBadgesCount,
        league: profile.league,
        rank: 0,
        isCurrentUser: true,
      ),
    );

    updated.sort((a, b) {
      final cmp = weekly
          ? b.weeklyXp.compareTo(a.weeklyXp)
          : b.totalXp.compareTo(a.totalXp);
      if (cmp != 0) return cmp;
      return b.totalXp.compareTo(a.totalXp);
    });

    return [
      for (int i = 0; i < updated.length; i++) updated[i].copyWith(rank: i + 1),
    ];
  }
}
