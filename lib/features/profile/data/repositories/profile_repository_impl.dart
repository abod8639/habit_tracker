import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/error/network_error_handler.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/auth/domain/entities/auth_entity.dart';
import 'package:habit_tracker/features/home/domain/entities/habit_entity.dart';
import 'package:habit_tracker/features/home/domain/repositories/habit_repository.dart';
import '../../domain/entities/friend_request_entity.dart';
import '../../domain/entities/leaderboard_entry_entity.dart';
import '../../domain/entities/league_tier.dart';
import '../../domain/entities/profile_bundle_entity.dart';
import '../../domain/entities/profile_customization.dart';
import '../../domain/entities/rival_duel_entity.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_local_datasource.dart';
import '../datasources/profile_remote_datasource.dart';
import '../datasources/profile_score_calculator.dart';
import '../models/badge_model.dart';
import '../models/duel_model.dart';
import '../models/user_profile_model.dart';
import 'profile_repository_helpers.dart';
import 'profile_social_delegate.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileLocalDataSource localDataSource;
  final ProfileRemoteDataSource remoteDataSource;
  final HabitRepository habitRepository;
  final AuthEntity? Function() currentUserProvider;

  late final ProfileSocialDelegate _socialDelegate;

  ProfileRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.habitRepository,
    required this.currentUserProvider,
  }) {
    _socialDelegate = ProfileSocialDelegate(
      localDataSource: localDataSource,
      remoteDataSource: remoteDataSource,
      currentUserProvider: currentUserProvider,
      refreshBundle: ({bool syncRemote = true}) =>
          getProfileBundle(syncRemote: syncRemote),
    );
  }

  @override
  ProfileBundleEntity? getCachedProfileBundle() {
    return localDataSource.getCachedProfileBundle()?.toEntity();
  }

  @override
  Future<Either<Failure, ProfileBundleEntity>> getProfileBundle({
    bool syncRemote = true,
  }) {
    return NetworkErrorHandler.guard(() async {
      final rawCached = localDataSource.getCachedProfileBundle()?.toEntity();
      final user = currentUserProvider();
      final bool isGuest = user == null;
      final String currentUid = user?.uid ?? 'guest';
      final cached =
          (rawCached != null && rawCached.profile.uid == currentUid)
          ? rawCached
          : null;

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

      String? customDisplayName = localDataSource.getCustomDisplayName(
        currentUid,
      );
      var customization = localDataSource.getProfileCustomization(currentUid);

      final now = DateTime.now();
      final weekKey = ProfileScoreCalculator.weekKeyFor(now);
      final dateKey = ProfileRepositoryHelpers.dateKeyFor(now);

      final rankState = localDataSource.getWeekRankState(currentUid);
      int? lastWeekRank = rankState.lastWeekRank ?? cached?.profile.lastWeekRank;
      if (rankState.weekKey != null &&
          rankState.weekKey != weekKey &&
          rankState.rank != null) {
        lastWeekRank = rankState.rank;
      }

      Map<String, DateTime> cloudBadgeDates = const {};
      bool fetchedCloudBadges = false;
      int cheerCount = cached?.profile.cheerCount ?? 0;
      List<String> rivalUids = localDataSource.getRivalUids(currentUid);

      if (!isGuest && syncRemote) {
        final remoteMeta = await _fetchRemoteUserMetadata(
          uid: user.uid,
          currentUid: currentUid,
          customDisplayName: customDisplayName,
          customization: customization,
          fallbackCheerCount: cheerCount,
          fallbackRivalUids: rivalUids,
        );
        cloudBadgeDates = remoteMeta.cloudBadgeDates;
        fetchedCloudBadges = remoteMeta.fetchedCloudBadges;
        customDisplayName = remoteMeta.customDisplayName;
        customization = remoteMeta.customization;
        cheerCount = remoteMeta.cheerCount;
        rivalUids = remoteMeta.rivalUids;
      }

      final seedBadges = ProfileRepositoryHelpers.mergeSeedBadges(
        localBadges: cached?.profile.badges ?? const [],
        cloudDates: cloudBadgeDates,
      );
      final seedMilestones = ProfileRepositoryHelpers.mergeSeedBadges(
        localBadges: cached?.profile.streakMilestones ?? const [],
        cloudDates: cloudBadgeDates,
      );

      UserProfileEntity profile = ProfileScoreCalculator.calculate(
        uid: currentUid,
        displayName: ProfileRepositoryHelpers.resolveDisplayName(
          user,
          customDisplayName: customDisplayName,
        ),
        email: user?.email,
        photoUrl: user?.photoUrl,
        isGuest: isGuest,
        habits: habits,
        heatmapData: heatmap,
        previousBadges: seedBadges,
        previousStreakMilestones: seedMilestones,
        now: now,
        lastSyncedAt: cached?.profile.lastSyncedAt,
        bio: customization.bio,
        equippedTitleId: customization.equippedTitleId,
        equippedFrameId: customization.equippedFrameId,
        pinnedBadgeIds: customization.pinnedBadgeIds,
        cheerCount: cheerCount,
        lastWeekRank: lastWeekRank,
        isPrivate: customization.isPrivate,
      );

      List<LeaderboardEntryEntity> weeklyLeaderboard =
          cached?.weeklyLeaderboard ?? const [];
      List<LeaderboardEntryEntity> allTimeLeaderboard =
          cached?.allTimeLeaderboard ?? const [];
      List<LeaderboardEntryEntity> leagueLeaderboard =
          cached?.leagueLeaderboard ?? const [];
      List<LeaderboardEntryEntity> rivalsLeaderboard =
          cached?.rivalsLeaderboard ?? const [];
      List<DuelViewEntity> duels = cached?.duels ?? const [];
      List<FriendRequestEntity> friendRequests =
          cached?.friendRequests ?? const [];
      final Set<String> cheeredTodayUids = localDataSource.getCheeredTodayUids(
        currentUid,
        dateKey,
      );
      final Set<String> dismissedDuelUids =
          localDataSource.getDismissedDuelUids(currentUid);
      bool isCloudSynced = false;

      if (!isGuest && syncRemote) {
        try {
          final synced = await _syncBoardsAndSocial(
            profile: profile,
            weekKey: weekKey,
            now: now,
            fetchedCloudBadges: fetchedCloudBadges,
            cloudBadgeDates: cloudBadgeDates,
            rivalUids: rivalUids,
            dismissedDuelUids: dismissedDuelUids,
          );
          profile = synced.profile;
          weeklyLeaderboard = synced.weeklyLeaderboard;
          allTimeLeaderboard = synced.allTimeLeaderboard;
          leagueLeaderboard = synced.leagueLeaderboard;
          rivalsLeaderboard = synced.rivalsLeaderboard;
          duels = synced.duels;
          friendRequests = synced.friendRequests;
          isCloudSynced = true;
        } catch (e, stack) {
          AppLogger.warning(
            'Cloud profile sync failed, using local profile & fallback board: $e',
            tag: 'ProfileRepositoryImpl',
            error: e,
            stackTrace: stack,
          );
          duels = _filterLocalDuels(
            duels: duels,
            profile: profile,
            weekKey: weekKey,
            dismissedDuelUids: dismissedDuelUids,
          );
        }
      } else {
        if (weeklyLeaderboard.isNotEmpty) {
          final hasMatchingLeaguePeers = leagueLeaderboard.any(
            (e) => e.uid != profile.uid && e.league == profile.league,
          );
          if (!hasMatchingLeaguePeers) {
            leagueLeaderboard = weeklyLeaderboard
                .where((e) => e.league == profile.league)
                .toList();
          }
        }
        duels = _filterLocalDuels(
          duels: duels,
          profile: profile,
          weekKey: weekKey,
          dismissedDuelUids: dismissedDuelUids,
        );
      }

      bool isEntryVisible(LeaderboardEntryEntity e) {
        return e.uid == profile.uid ||
            !e.isPrivate ||
            rivalUids.contains(e.uid);
      }

      weeklyLeaderboard = ProfileRepositoryHelpers.withCurrentUserFallback(
        board: weeklyLeaderboard.where(isEntryVisible).toList(),
        profile: profile,
        weekly: true,
      );
      allTimeLeaderboard = ProfileRepositoryHelpers.withCurrentUserFallback(
        board: allTimeLeaderboard.where(isEntryVisible).toList(),
        profile: profile,
        weekly: false,
      );
      leagueLeaderboard = ProfileRepositoryHelpers.withCurrentUserFallback(
        board: leagueLeaderboard
            .where(
              (e) =>
                  (e.league == profile.league || e.uid == profile.uid) &&
                  isEntryVisible(e),
            )
            .toList(),
        profile: profile,
        weekly: true,
      );
      if (rivalsLeaderboard.isNotEmpty || rivalUids.isNotEmpty) {
        rivalsLeaderboard = ProfileRepositoryHelpers.withCurrentUserFallback(
          board: rivalsLeaderboard,
          profile: profile,
          weekly: true,
        );
      }

      final weeklyRank = ProfileRepositoryHelpers.findUserRank(
        weeklyLeaderboard,
        profile.uid,
      );
      final globalRank = ProfileRepositoryHelpers.findUserRank(
        allTimeLeaderboard,
        profile.uid,
      );

      profile = profile.copyWith(
        weeklyRank: weeklyRank,
        globalRank: globalRank,
        lastWeekRank: lastWeekRank,
      );

      await localDataSource.saveWeekRankState(
        currentUid,
        weekKey: weekKey,
        currentRank: weeklyRank,
        lastWeekRank: lastWeekRank,
      );

      final bundle = ProfileBundleEntity(
        profile: profile,
        weeklyLeaderboard: weeklyLeaderboard,
        allTimeLeaderboard: allTimeLeaderboard,
        leagueLeaderboard: leagueLeaderboard,
        rivalsLeaderboard: rivalsLeaderboard,
        duels: duels,
        friendRequests: friendRequests,
        cheeredTodayUids: cheeredTodayUids,
        isCloudSynced: isCloudSynced,
      );

      await localDataSource.cacheProfileBundle(
        ProfileBundleModel.fromEntity(bundle),
      );

      return bundle;
    });
  }

  Future<
    ({
      Map<String, DateTime> cloudBadgeDates,
      bool fetchedCloudBadges,
      String? customDisplayName,
      ProfileCustomizationLocalData customization,
      int cheerCount,
      List<String> rivalUids,
    })
  >
  _fetchRemoteUserMetadata({
    required String uid,
    required String currentUid,
    required String? customDisplayName,
    required ProfileCustomizationLocalData customization,
    required int fallbackCheerCount,
    required List<String> fallbackRivalUids,
  }) async {
    Map<String, DateTime> cloudBadgeDates = const {};
    bool fetchedCloudBadges = false;
    String? resolvedName = customDisplayName;
    var resolvedCustomization = customization;
    int cheerCount = fallbackCheerCount;
    List<String> rivalUids = fallbackRivalUids;

    await Future.wait([
      () async {
        try {
          cloudBadgeDates = await remoteDataSource.fetchUnlockedBadgeDates(
            uid: uid,
          );
          fetchedCloudBadges = true;
        } catch (e, stack) {
          AppLogger.warning(
            'Failed to fetch unlocked badge dates from Firestore: $e',
            tag: 'ProfileRepositoryImpl',
            error: e,
            stackTrace: stack,
          );
        }
      }(),
      if (resolvedName == null)
        () async {
          try {
            final cloudName = await remoteDataSource.fetchUserDisplayName(
              uid: uid,
            );
            if (cloudName != null && cloudName.isNotEmpty) {
              resolvedName = cloudName;
              await localDataSource.saveCustomDisplayName(
                currentUid,
                cloudName,
              );
            }
          } catch (e, stack) {
            AppLogger.warning(
              'Failed to fetch user displayName from Firestore: $e',
              tag: 'ProfileRepositoryImpl',
              error: e,
              stackTrace: stack,
            );
          }
        }(),
      if (ProfileRepositoryHelpers.isCustomizationEmpty(resolvedCustomization))
        () async {
          try {
            final cloudCustom = await remoteDataSource.fetchUserCustomization(
              uid: uid,
            );
            if (cloudCustom != null) {
              resolvedCustomization = cloudCustom;
              await localDataSource.saveProfileCustomization(
                currentUid,
                cloudCustom,
              );
            }
          } catch (e, stack) {
            AppLogger.warning(
              'Failed to fetch user profile customization: $e',
              tag: 'ProfileRepositoryImpl',
              error: e,
              stackTrace: stack,
            );
          }
        }(),
      () async {
        try {
          cheerCount = await remoteDataSource.fetchCheerCount(uid: uid);
        } catch (e, stack) {
          AppLogger.warning(
            'Failed to fetch cheer count: $e',
            tag: 'ProfileRepositoryImpl',
            error: e,
            stackTrace: stack,
          );
        }
      }(),
      () async {
        try {
          rivalUids = await remoteDataSource.fetchRivalUids(uid: uid);
          await localDataSource.saveRivalUids(currentUid, rivalUids);
        } catch (e, stack) {
          AppLogger.warning(
            'Failed to fetch rival UIDs: $e',
            tag: 'ProfileRepositoryImpl',
            error: e,
            stackTrace: stack,
          );
        }
      }(),
    ]);

    return (
      cloudBadgeDates: cloudBadgeDates,
      fetchedCloudBadges: fetchedCloudBadges,
      customDisplayName: resolvedName,
      customization: resolvedCustomization,
      cheerCount: cheerCount,
      rivalUids: rivalUids,
    );
  }

  Future<
    ({
      UserProfileEntity profile,
      List<LeaderboardEntryEntity> weeklyLeaderboard,
      List<LeaderboardEntryEntity> allTimeLeaderboard,
      List<LeaderboardEntryEntity> leagueLeaderboard,
      List<LeaderboardEntryEntity> rivalsLeaderboard,
      List<DuelViewEntity> duels,
      List<FriendRequestEntity> friendRequests,
    })
  >
  _syncBoardsAndSocial({
    required UserProfileEntity profile,
    required String weekKey,
    required DateTime now,
    required bool fetchedCloudBadges,
    required Map<String, DateTime> cloudBadgeDates,
    required List<String> rivalUids,
    required Set<String> dismissedDuelUids,
  }) async {
    final profileModel = UserProfileModel.fromEntity(profile);
    final badgesToUpload = fetchedCloudBadges
        ? ProfileRepositoryHelpers.collectMissingCloudBadges(
            badges: profile.badges,
            milestones: profile.streakMilestones,
            cloudDates: cloudBadgeDates,
          )
        : const <BadgeModel>[];

    await Future.wait([
      remoteDataSource.upsertPublicProfile(profileModel, weekKey: weekKey),
      if (badgesToUpload.isNotEmpty)
        remoteDataSource.upsertUnlockedBadges(
          uid: profile.uid,
          badges: badgesToUpload,
        ),
    ]);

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

    final weeklyLeaderboard = boardResults[0].map((e) => e.toEntity()).toList();
    final allTimeLeaderboard = boardResults[1]
        .map((e) => e.toEntity())
        .toList();
    final updatedProfile = profile.copyWith(lastSyncedAt: now);

    List<LeaderboardEntryEntity> leagueLeaderboard;
    try {
      final leagueModels = await remoteDataSource.fetchLeaderboard(
        weekly: true,
        weekKey: weekKey,
        league: updatedProfile.league,
        currentUid: updatedProfile.uid,
      );
      leagueLeaderboard = leagueModels.map((e) => e.toEntity()).toList();
    } catch (e, stack) {
      AppLogger.warning(
        'League-filtered leaderboard fallback applied: $e',
        tag: 'ProfileRepositoryImpl',
        error: e,
        stackTrace: stack,
      );
      leagueLeaderboard = weeklyLeaderboard
          .where((e) => e.league == updatedProfile.league)
          .toList();
    }

    List<DuelModel> rawDuels = const [];
    try {
      rawDuels = await remoteDataSource.fetchDuelsForUser(
        uid: updatedProfile.uid,
        weekKey: weekKey,
      );
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to fetch user duels: $e',
        tag: 'ProfileRepositoryImpl',
        error: e,
        stackTrace: stack,
      );
    }

    List<FriendRequestEntity> friendRequests = const [];
    try {
      final rawRequests = await remoteDataSource.fetchFriendRequestsForUser(
        uid: updatedProfile.uid,
      );
      friendRequests = rawRequests.map((r) => r.toEntity()).toList();
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to fetch friend requests: $e',
        tag: 'ProfileRepositoryImpl',
        error: e,
        stackTrace: stack,
      );
    }

    final duelOpponentUids = rawDuels
        .map((d) => d.toEntity().opponentUidFor(updatedProfile.uid))
        .where((id) => id.isNotEmpty)
        .toSet();

    final requestPeerUids = friendRequests
        .map(
          (r) => r.senderUid == updatedProfile.uid ? r.targetUid : r.senderUid,
        )
        .where((id) => id.isNotEmpty)
        .toSet();

    final allPeerUids = <String>{
      ...rivalUids,
      ...duelOpponentUids,
      ...requestPeerUids,
    };
    final Map<String, LeaderboardEntryEntity> peerMap = {};
    if (allPeerUids.isNotEmpty) {
      try {
        final peerModels = await remoteDataSource.fetchProfilesByUids(
          uids: allPeerUids.toList(),
          weekKey: weekKey,
          currentUid: updatedProfile.uid,
        );
        for (final m in peerModels) {
          peerMap[m.uid] = m.toEntity();
        }
      } catch (e, stack) {
        AppLogger.warning(
          'Failed to fetch peer profiles for rivals/duels: $e',
          tag: 'ProfileRepositoryImpl',
          error: e,
          stackTrace: stack,
        );
      }
    }

    final rivalsLeaderboard = [
      for (final rUid in rivalUids)
        if (peerMap.containsKey(rUid)) peerMap[rUid]!,
    ];

    final myEntry = ProfileRepositoryHelpers.entryFromProfile(updatedProfile);
    final duels = rawDuels
        .where((dModel) {
          final d = dModel.toEntity();
          final oppUid = d.opponentUidFor(updatedProfile.uid);
          return !dismissedDuelUids.contains(oppUid);
        })
        .map((dModel) {
          final d = dModel.toEntity();
          final oppUid = d.opponentUidFor(updatedProfile.uid);
          final oppEntry =
              peerMap[oppUid] ??
              LeaderboardEntryEntity(
                uid: oppUid,
                displayName: d.opponentNameFor(updatedProfile.uid),
                weeklyXp: 0,
                totalXp: 0,
                level: 1,
                currentStreak: 0,
                league: LeagueTier.bronze,
                rank: 0,
              );
          return DuelViewEntity(duel: d, me: myEntry, opponent: oppEntry);
        })
        .toList();

    return (
      profile: updatedProfile,
      weeklyLeaderboard: weeklyLeaderboard,
      allTimeLeaderboard: allTimeLeaderboard,
      leagueLeaderboard: leagueLeaderboard,
      rivalsLeaderboard: rivalsLeaderboard,
      duels: duels,
      friendRequests: friendRequests,
    );
  }

  List<DuelViewEntity> _filterLocalDuels({
    required List<DuelViewEntity> duels,
    required UserProfileEntity profile,
    required String weekKey,
    required Set<String> dismissedDuelUids,
  }) {
    final myEntry = ProfileRepositoryHelpers.entryFromProfile(profile);
    return duels
        .where(
          (dv) =>
              dv.duel.weekKey == weekKey &&
              !dismissedDuelUids.contains(
                dv.duel.opponentUidFor(profile.uid),
              ),
        )
        .map(
          (dv) => DuelViewEntity(
            duel: dv.duel,
            me: myEntry,
            opponent: dv.opponent,
          ),
        )
        .toList();
  }

  @override
  Future<Either<Failure, List<LeaderboardEntryEntity>>> getLeaderboard({
    bool weekly = true,
    LeagueTier? league,
    int limit = 30,
  }) {
    return NetworkErrorHandler.guard(() async {
      final user = currentUserProvider();
      final weekKey = ProfileScoreCalculator.weekKeyFor(DateTime.now());
      final models = await remoteDataSource.fetchLeaderboard(
        weekly: weekly,
        weekKey: weekKey,
        league: league,
        limit: limit,
        currentUid: user?.uid,
      );
      final currentUid = user?.uid ?? '';
      final rivalUids = currentUid.isNotEmpty
          ? localDataSource.getRivalUids(currentUid).toSet()
          : const <String>{};
      final filtered = models
          .map((e) => e.toEntity())
          .where(
            (e) =>
                e.uid == currentUid ||
                !e.isPrivate ||
                rivalUids.contains(e.uid),
          )
          .toList();
      return [
        for (int i = 0; i < filtered.length; i++)
          filtered[i].copyWith(rank: i + 1),
      ];
    });
  }

  @override
  Future<Either<Failure, ProfileBundleEntity>> updateDisplayName(
    String displayName,
  ) async {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) {
      return const Left(ValidationFailure('Please enter your name'));
    }
    if (trimmed.length > 80) {
      return const Left(
        ValidationFailure('Name must be 80 characters or fewer'),
      );
    }

    final user = currentUserProvider();
    final bool isGuest = user == null;
    final String currentUid = user?.uid ?? 'guest';

    return NetworkErrorHandler.guard(() async {
      await localDataSource.saveCustomDisplayName(currentUid, trimmed);

      if (!isGuest) {
        try {
          await remoteDataSource.updateUserDisplayName(
            uid: currentUid,
            displayName: trimmed,
          );
        } catch (e, stack) {
          AppLogger.warning(
            'Failed to update displayName remotely, kept local nickname: $e',
            tag: 'ProfileRepositoryImpl',
            error: e,
            stackTrace: stack,
          );
        }
      }

      final result = await getProfileBundle(syncRemote: !isGuest);
      return result.fold((f) => throw f, (bundle) => bundle);
    });
  }

  @override
  Future<Either<Failure, ProfileBundleEntity>> updateProfileCustomization({
    String? displayName,
    String? bio,
    String? equippedTitleId,
    String? equippedFrameId,
    bool resetFrameToAuto = false,
    List<String>? pinnedBadgeIds,
    bool? isPrivate,
  }) async {
    final user = currentUserProvider();
    final bool isGuest = user == null;
    final String currentUid = user?.uid ?? 'guest';

    if (displayName != null) {
      final trimmedName = displayName.trim();
      if (trimmedName.isEmpty) {
        return const Left(ValidationFailure('Please enter your name'));
      }
      if (trimmedName.length > 80) {
        return const Left(
          ValidationFailure('Name must be 80 characters or fewer'),
        );
      }
    }

    return NetworkErrorHandler.guard(() async {
      if (displayName != null) {
        await localDataSource.saveCustomDisplayName(
          currentUid,
          displayName.trim(),
        );
      }

      final existing = localDataSource.getProfileCustomization(currentUid);
      final String? nextBio = bio != null
          ? (bio.trim().isEmpty
                ? null
                : bio.trim().substring(
                    0,
                    bio.trim().length > ProfileCustomization.maxBioLength
                        ? ProfileCustomization.maxBioLength
                        : bio.trim().length,
                  ))
          : existing.bio;

      final List<String> nextPinned = pinnedBadgeIds != null
          ? pinnedBadgeIds
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty)
                .toSet()
                .take(ProfileCustomization.maxPinnedBadges)
                .toList()
          : existing.pinnedBadgeIds;

      final String? nextFrameId = resetFrameToAuto
          ? null
          : (equippedFrameId ?? existing.equippedFrameId);

      final updatedCustom = ProfileCustomizationLocalData(
        bio: nextBio,
        equippedTitleId: equippedTitleId ?? existing.equippedTitleId,
        equippedFrameId: nextFrameId,
        pinnedBadgeIds: nextPinned,
        isPrivate: isPrivate ?? existing.isPrivate,
      );

      await localDataSource.saveProfileCustomization(currentUid, updatedCustom);

      if (!isGuest) {
        try {
          await remoteDataSource.updateUserCustomization(
            uid: currentUid,
            displayName: displayName?.trim(),
            bio: updatedCustom.bio,
            equippedTitleId: updatedCustom.equippedTitleId,
            equippedFrameId: updatedCustom.equippedFrameId,
            pinnedBadgeIds: updatedCustom.pinnedBadgeIds,
            isPrivate: updatedCustom.isPrivate,
          );
        } catch (e, stack) {
          AppLogger.warning(
            'Failed to sync profile customization remotely: $e',
            tag: 'ProfileRepositoryImpl',
            error: e,
            stackTrace: stack,
          );
        }
      }

      final result = await getProfileBundle(syncRemote: !isGuest);
      return result.fold((f) => throw f, (bundle) => bundle);
    });
  }

  @override
  Future<Either<Failure, ProfileBundleEntity>> addRivalByFriendCode(
    String friendCode,
  ) => _socialDelegate.addRivalByFriendCode(friendCode);

  @override
  Future<Either<Failure, ProfileBundleEntity>> addRivalByUid(String rivalUid) =>
      _socialDelegate.addRivalByUid(rivalUid);

  @override
  Future<Either<Failure, ProfileBundleEntity>> removeRival(String rivalUid) =>
      _socialDelegate.removeRival(rivalUid);

  @override
  Future<Either<Failure, ProfileBundleEntity>> sendCheer(String targetUid) =>
      _socialDelegate.sendCheer(targetUid);

  @override
  Future<Either<Failure, ProfileBundleEntity>> createDuel({
    required String opponentUid,
    required String opponentName,
  }) => _socialDelegate.createDuel(
    opponentUid: opponentUid,
    opponentName: opponentName,
  );

  @override
  Future<Either<Failure, ProfileBundleEntity>> respondToDuel({
    required String duelId,
    required bool accept,
  }) => _socialDelegate.respondToDuel(duelId: duelId, accept: accept);

  @override
  Future<Either<Failure, ProfileBundleEntity>> sendFriendRequest(
    String friendCode,
  ) => _socialDelegate.sendFriendRequest(friendCode);

  @override
  Future<Either<Failure, ProfileBundleEntity>> respondToFriendRequest({
    required String requestId,
    required bool accept,
  }) => _socialDelegate.respondToFriendRequest(
    requestId: requestId,
    accept: accept,
  );

  @override
  Future<Either<Failure, ProfileBundleEntity>> cancelFriendRequest(
    String requestId,
  ) => _socialDelegate.cancelFriendRequest(requestId);

  @override
  Stream<List<FriendRequestEntity>> watchIncomingFriendRequests(String uid) {
    return remoteDataSource
        .watchIncomingFriendRequests(uid: uid)
        .map((models) => models.map((m) => m.toEntity()).toList());
  }

  @override
  Stream<List<DuelEntity>> watchDuelsForUser({
    required String uid,
    required String weekKey,
  }) {
    return remoteDataSource
        .watchDuelsForUser(uid: uid, weekKey: weekKey)
        .map((models) => models.map((m) => m.toEntity()).toList());
  }

  @override
  Stream<LeaderboardEntryEntity?> watchPublicProfile({
    required String uid,
    required String weekKey,
    String? currentUid,
  }) {
    return remoteDataSource
        .watchPublicProfile(
          uid: uid,
          weekKey: weekKey,
          currentUid: currentUid,
        )
        .map((model) => model?.toEntity());
  }

  @override
  SocialAlertSnapshot getSocialAlertSnapshot(String uid) {
    final data = localDataSource.getSocialAlertState(uid);
    return SocialAlertSnapshot(
      friendRequestsInitialized: data.friendRequestsInitialized,
      duelsInitialized: data.duelsInitialized,
      weekKey: data.weekKey,
      seenFriendRequestIds: data.seenFriendRequestIds,
      seenDuelStatuses: data.seenDuelStatuses,
      duelOpponentLeadingState: data.duelOpponentLeadingState,
    );
  }

  @override
  Future<void> saveSocialAlertSnapshot(
    String uid,
    SocialAlertSnapshot snapshot,
  ) {
    return localDataSource.saveSocialAlertState(
      uid,
      SocialAlertStateData(
        friendRequestsInitialized: snapshot.friendRequestsInitialized,
        duelsInitialized: snapshot.duelsInitialized,
        weekKey: snapshot.weekKey,
        seenFriendRequestIds: snapshot.seenFriendRequestIds,
        seenDuelStatuses: snapshot.seenDuelStatuses,
        duelOpponentLeadingState: snapshot.duelOpponentLeadingState,
      ),
    );
  }
}
