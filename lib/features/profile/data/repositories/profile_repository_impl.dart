import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/error/network_error_handler.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/auth/domain/entities/auth_entity.dart';
import 'package:habit_tracker/features/home/domain/entities/habit_entity.dart';
import 'package:habit_tracker/features/home/domain/repositories/habit_repository.dart';
import '../../domain/entities/badge_entity.dart';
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
import '../models/friend_request_model.dart';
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
      final dateKey = _dateKeyFor(now);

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
        try {
          cloudBadgeDates = await remoteDataSource.fetchUnlockedBadgeDates(
            uid: user.uid,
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

        if (customDisplayName == null) {
          try {
            final cloudName = await remoteDataSource.fetchUserDisplayName(
              uid: user.uid,
            );
            if (cloudName != null && cloudName.isNotEmpty) {
              customDisplayName = cloudName;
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
        }

        if (_isCustomizationEmpty(customization)) {
          try {
            final cloudCustom = await remoteDataSource.fetchUserCustomization(
              uid: user.uid,
            );
            if (cloudCustom != null) {
              customization = cloudCustom;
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
        }

        try {
          cheerCount = await remoteDataSource.fetchCheerCount(uid: user.uid);
        } catch (e, stack) {
          AppLogger.warning(
            'Failed to fetch cheer count: $e',
            tag: 'ProfileRepositoryImpl',
            error: e,
            stackTrace: stack,
          );
        }

        try {
          rivalUids = await remoteDataSource.fetchRivalUids(uid: user.uid);
          await localDataSource.saveRivalUids(currentUid, rivalUids);
        } catch (e, stack) {
          AppLogger.warning(
            'Failed to fetch rival UIDs: $e',
            tag: 'ProfileRepositoryImpl',
            error: e,
            stackTrace: stack,
          );
        }
      }

      final seedBadges = _mergeSeedBadges(
        localBadges: cached?.profile.badges ?? const [],
        cloudDates: cloudBadgeDates,
      );
      final seedMilestones = _mergeSeedBadges(
        localBadges: cached?.profile.streakMilestones ?? const [],
        cloudDates: cloudBadgeDates,
      );

      UserProfileEntity profile = ProfileScoreCalculator.calculate(
        uid: currentUid,
        displayName: _resolveDisplayName(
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
          final profileModel = UserProfileModel.fromEntity(profile);
          final badgesToUpload = fetchedCloudBadges
              ? _collectMissingCloudBadges(
                  badges: profile.badges,
                  milestones: profile.streakMilestones,
                  cloudDates: cloudBadgeDates,
                )
              : const <BadgeModel>[];

          await Future.wait([
            remoteDataSource.upsertPublicProfile(
              profileModel,
              weekKey: weekKey,
            ),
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

          weeklyLeaderboard = boardResults[0]
              .map((e) => e.toEntity())
              .toList();
          allTimeLeaderboard = boardResults[1]
              .map((e) => e.toEntity())
              .toList();
          isCloudSynced = true;
          profile = profile.copyWith(lastSyncedAt: now);

          try {
            final leagueModels = await remoteDataSource.fetchLeaderboard(
              weekly: true,
              weekKey: weekKey,
              league: profile.league,
              currentUid: profile.uid,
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
                .where((e) => e.league == profile.league)
                .toList();
          }

          List<DuelModel> rawDuels = const [];
          try {
            rawDuels = await remoteDataSource.fetchDuelsForUser(
              uid: profile.uid,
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

          List<FriendRequestModel> rawRequests = const [];
          try {
            rawRequests = await remoteDataSource.fetchFriendRequestsForUser(
              uid: profile.uid,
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
              .map((d) => d.toEntity().opponentUidFor(profile.uid))
              .where((id) => id.isNotEmpty)
              .toSet();

          final requestPeerUids = friendRequests
              .map((r) => r.senderUid == profile.uid ? r.targetUid : r.senderUid)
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
                currentUid: profile.uid,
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

          rivalsLeaderboard = [
            for (final rUid in rivalUids)
              if (peerMap.containsKey(rUid)) peerMap[rUid]!,
          ];

          final myEntry = _entryFromProfile(profile);
          duels = rawDuels
              .where((dModel) {
                final d = dModel.toEntity();
                final oppUid = d.opponentUidFor(profile.uid);
                return !dismissedDuelUids.contains(oppUid);
              })
              .map((dModel) {
            final d = dModel.toEntity();
            final oppUid = d.opponentUidFor(profile.uid);
            final oppEntry =
                peerMap[oppUid] ??
                LeaderboardEntryEntity(
                  uid: oppUid,
                  displayName: d.opponentNameFor(profile.uid),
                  weeklyXp: 0,
                  totalXp: 0,
                  level: 1,
                  currentStreak: 0,
                  league: LeagueTier.bronze,
                  rank: 0,
                );
            return DuelViewEntity(duel: d, me: myEntry, opponent: oppEntry);
          }).toList();
        } catch (e, stack) {
          AppLogger.warning(
            'Cloud profile sync failed, using local profile & fallback board: $e',
            tag: 'ProfileRepositoryImpl',
            error: e,
            stackTrace: stack,
          );
          final myEntry = _entryFromProfile(profile);
          duels = duels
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
        final myEntry = _entryFromProfile(profile);
        duels = duels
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

      bool isEntryVisible(LeaderboardEntryEntity e) {
        return e.uid == profile.uid ||
            !e.isPrivate ||
            rivalUids.contains(e.uid);
      }

      weeklyLeaderboard = _withCurrentUserFallback(
        board: weeklyLeaderboard.where(isEntryVisible).toList(),
        profile: profile,
        weekly: true,
      );
      allTimeLeaderboard = _withCurrentUserFallback(
        board: allTimeLeaderboard.where(isEntryVisible).toList(),
        profile: profile,
        weekly: false,
      );
      leagueLeaderboard = _withCurrentUserFallback(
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
        rivalsLeaderboard = _withCurrentUserFallback(
          board: rivalsLeaderboard,
          profile: profile,
          weekly: true,
        );
      }

      final weeklyRank = _findUserRank(weeklyLeaderboard, profile.uid);
      final globalRank = _findUserRank(allTimeLeaderboard, profile.uid);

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

    try {
      await localDataSource.saveCustomDisplayName(currentUid, trimmed);
    } catch (e, stack) {
      return Left(NetworkErrorHandler.handle(e, stack));
    }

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

    return getProfileBundle(syncRemote: !isGuest);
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
      await localDataSource.saveCustomDisplayName(currentUid, trimmedName);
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

    try {
      await localDataSource.saveProfileCustomization(currentUid, updatedCustom);
    } catch (e, stack) {
      return Left(NetworkErrorHandler.handle(e, stack));
    }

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

    return getProfileBundle(syncRemote: !isGuest);
  }

  @override
  Future<Either<Failure, ProfileBundleEntity>> addRivalByFriendCode(
    String friendCode,
  ) async {
    final user = currentUserProvider();
    if (user == null) {
      return const Left(
        ValidationFailure('Sign in to add rivals by friend code'),
      );
    }
    String normalized = friendCode
        .trim()
        .toUpperCase()
        .replaceAll('-', '')
        .replaceAll(' ', '');
    if (normalized.startsWith('CODE:')) {
      normalized = normalized.substring(5).trim();
    }
    if (normalized.startsWith('كود:')) {
      normalized = normalized.substring(4).trim();
    }
    if (!normalized.startsWith('HT') && normalized.length == 6) {
      normalized = 'HT$normalized';
    }
    if (normalized.isEmpty) {
      return const Left(ValidationFailure('Please enter a friend code'));
    }
    if (normalized == ProfileCustomization.friendCodeForUid(user.uid)) {
      return const Left(
        ValidationFailure('You cannot add your own friend code'),
      );
    }

    try {
      final weekKey = ProfileScoreCalculator.weekKeyFor(DateTime.now());
      final found = await remoteDataSource.fetchProfileByFriendCode(
        friendCode: normalized,
        weekKey: weekKey,
        currentUid: user.uid,
      );
      if (found == null) {
        return const Left(
          ValidationFailure('No player found with that friend code'),
        );
      }
      if (found.uid == user.uid) {
        return const Left(
          ValidationFailure('You cannot add yourself as a rival'),
        );
      }
      return await addRivalByUid(found.uid);
    } catch (e, stack) {
      return Left(NetworkErrorHandler.handle(e, stack));
    }
  }

  @override
  Future<Either<Failure, ProfileBundleEntity>> addRivalByUid(
    String rivalUid,
  ) async {
    final user = currentUserProvider();
    if (user == null) {
      return const Left(ValidationFailure('Sign in to add rivals'));
    }
    final target = rivalUid.trim();
    if (target.isEmpty || target == user.uid || target == 'guest') {
      return const Left(ValidationFailure('Invalid rival selection'));
    }

    try {
      await remoteDataSource.addRival(uid: user.uid, rivalUid: target);
      final updated = localDataSource.getRivalUids(user.uid).toSet()
        ..add(target);
      await localDataSource.saveRivalUids(user.uid, updated.toList());
      await localDataSource.removeDismissedDuelUid(user.uid, target);
      return await getProfileBundle(syncRemote: true);
    } catch (e, stack) {
      return Left(NetworkErrorHandler.handle(e, stack));
    }
  }

  @override
  Future<Either<Failure, ProfileBundleEntity>> removeRival(
    String rivalUid,
  ) async {
    final user = currentUserProvider();
    if (user == null) {
      return const Left(ValidationFailure('Sign in to manage rivals'));
    }
    try {
      await remoteDataSource.removeRival(uid: user.uid, rivalUid: rivalUid);
      final updated = localDataSource
          .getRivalUids(user.uid)
          .where((id) => id != rivalUid)
          .toList();
      await localDataSource.saveRivalUids(user.uid, updated);
      await localDataSource.addDismissedDuelUid(user.uid, rivalUid);
      return await getProfileBundle(syncRemote: true);
    } catch (e, stack) {
      return Left(NetworkErrorHandler.handle(e, stack));
    }
  }

  @override
  Future<Either<Failure, ProfileBundleEntity>> sendCheer(
    String targetUid,
  ) async {
    final user = currentUserProvider();
    if (user == null) {
      return const Left(ValidationFailure('Sign in to send cheers'));
    }
    if (targetUid.isEmpty || targetUid == user.uid) {
      return const Left(ValidationFailure('Cannot cheer yourself'));
    }
    final dateKey = _dateKeyFor(DateTime.now());
    final alreadyCheered = localDataSource
        .getCheeredTodayUids(user.uid, dateKey)
        .contains(targetUid);
    if (alreadyCheered) {
      return const Left(
        ValidationFailure('You already cheered this player today'),
      );
    }

    try {
      final remoteAlready = await remoteDataSource.hasCheeredToday(
        targetUid: targetUid,
        senderUid: user.uid,
        dateKey: dateKey,
      );
      if (remoteAlready) {
        await localDataSource.markCheeredToday(user.uid, dateKey, targetUid);
        return await getProfileBundle(syncRemote: true);
      }

      await remoteDataSource.sendDailyCheer(
        targetUid: targetUid,
        senderUid: user.uid,
        dateKey: dateKey,
      );
      await localDataSource.markCheeredToday(user.uid, dateKey, targetUid);
      return await getProfileBundle(syncRemote: true);
    } catch (e, stack) {
      return Left(NetworkErrorHandler.handle(e, stack));
    }
  }

  @override
  Future<Either<Failure, ProfileBundleEntity>> createDuel({
    required String opponentUid,
    required String opponentName,
  }) async {
    final user = currentUserProvider();
    if (user == null) {
      return const Left(ValidationFailure('Sign in to start a 1v1 duel'));
    }
    final cleanOpponentUid = opponentUid.trim();
    if (cleanOpponentUid.isEmpty ||
        cleanOpponentUid == user.uid ||
        cleanOpponentUid == 'guest') {
      return const Left(ValidationFailure('Invalid duel opponent'));
    }

    try {
      final now = DateTime.now();
      final weekKey = ProfileScoreCalculator.weekKeyFor(now);
      final duelId = DuelEntity.deterministicId(
        weekKey: weekKey,
        uidA: user.uid,
        uidB: cleanOpponentUid,
      );

      final existingDuels = await remoteDataSource.fetchDuelsForUser(
        uid: user.uid,
        weekKey: weekKey,
      );
      if (existingDuels.any((d) => d.id == duelId)) {
        return const Left(
          ValidationFailure('A duel with this player already exists this week'),
        );
      }

      final cached = getCachedProfileBundle();
      final rawMyName =
          (cached?.profile.uid == user.uid
              ? cached?.profile.displayName
              : null) ??
          localDataSource.getCustomDisplayName(user.uid) ??
          user.displayName ??
          'Habit Hero';
      final safeMyName = _clampName(rawMyName, fallback: 'Habit Hero');
      final safeOpponentName = _clampName(opponentName, fallback: 'Opponent');

      final duel = DuelModel(
        id: duelId,
        challengerUid: user.uid,
        challengerName: safeMyName,
        opponentUid: cleanOpponentUid,
        opponentName: safeOpponentName,
        weekKey: weekKey,
        status: DuelStatus.pending,
        createdAt: now,
        updatedAt: now,
      );

      await remoteDataSource.createDuel(duel);
      return await getProfileBundle(syncRemote: true);
    } catch (e, stack) {
      return Left(NetworkErrorHandler.handle(e, stack));
    }
  }

  @override
  Future<Either<Failure, ProfileBundleEntity>> respondToDuel({
    required String duelId,
    required bool accept,
  }) async {
    final user = currentUserProvider();
    if (user == null) {
      return const Left(ValidationFailure('Sign in to respond to duels'));
    }
    try {
      await remoteDataSource.respondToDuel(
        duelId: duelId,
        status: accept ? DuelStatus.active : DuelStatus.declined,
      );
      return await getProfileBundle(syncRemote: true);
    } catch (e, stack) {
      return Left(NetworkErrorHandler.handle(e, stack));
    }
  }

  @override
  Future<Either<Failure, ProfileBundleEntity>> sendFriendRequest(
    String friendCode,
  ) async {
    final user = currentUserProvider();
    if (user == null) {
      return const Left(
        ValidationFailure('Sign in to send friend requests'),
      );
    }
    String normalized = friendCode
        .trim()
        .toUpperCase()
        .replaceAll('-', '')
        .replaceAll(' ', '');
    if (normalized.startsWith('CODE:')) {
      normalized = normalized.substring(5).trim();
    }
    if (normalized.startsWith('كود:')) {
      normalized = normalized.substring(4).trim();
    }
    if (!normalized.startsWith('HT') && normalized.length == 6) {
      normalized = 'HT$normalized';
    }
    if (normalized.isEmpty) {
      return const Left(ValidationFailure('Please enter a friend code'));
    }
    if (normalized == ProfileCustomization.friendCodeForUid(user.uid)) {
      return const Left(
        ValidationFailure('You cannot send a friend request to yourself'),
      );
    }

    try {
      final weekKey = ProfileScoreCalculator.weekKeyFor(DateTime.now());
      final found = await remoteDataSource.fetchProfileByFriendCode(
        friendCode: normalized,
        weekKey: weekKey,
        currentUid: user.uid,
      );
      if (found == null) {
        return const Left(
          ValidationFailure('No player found with that friend code'),
        );
      }
      if (found.uid == user.uid) {
        return const Left(
          ValidationFailure('You cannot send a friend request to yourself'),
        );
      }

      final existingRivals = localDataSource.getRivalUids(user.uid);
      if (existingRivals.contains(found.uid)) {
        return const Left(
          ValidationFailure('This player is already in your rivals list'),
        );
      }

      final cached = getCachedProfileBundle();
      final myName = _clampName(
        cached?.profile.displayName ??
            localDataSource.getCustomDisplayName(user.uid) ??
            user.displayName ??
            'Habit Hero',
        fallback: 'Habit Hero',
      );
      final myCode = ProfileCustomization.friendCodeForUid(user.uid);
      final requestId = FriendRequestEntity.deterministicId(
        senderUid: user.uid,
        targetUid: found.uid,
      );

      final req = FriendRequestModel(
        id: requestId,
        senderUid: user.uid,
        senderName: myName,
        senderPhotoUrl: user.photoUrl,
        senderFriendCode: myCode,
        targetUid: found.uid,
        targetName: _clampName(found.displayName, fallback: 'User'),
        targetFriendCode:
            found.friendCode ?? ProfileCustomization.friendCodeForUid(found.uid),
        status: FriendRequestStatus.pending,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await remoteDataSource.sendFriendRequest(req);
      return await getProfileBundle(syncRemote: true);
    } catch (e, stack) {
      return Left(NetworkErrorHandler.handle(e, stack));
    }
  }

  @override
  Future<Either<Failure, ProfileBundleEntity>> respondToFriendRequest({
    required String requestId,
    required bool accept,
  }) async {
    final user = currentUserProvider();
    if (user == null) {
      return const Left(ValidationFailure('Sign in to respond to requests'));
    }
    try {
      await remoteDataSource.respondToFriendRequest(
        requestId: requestId,
        status: accept
            ? FriendRequestStatus.accepted
            : FriendRequestStatus.declined,
      );

      if (accept) {
        final parts = requestId.split('_');
        if (parts.length >= 2) {
          final senderUid = parts[0];
          await remoteDataSource.addRival(uid: user.uid, rivalUid: senderUid);
          try {
            await remoteDataSource.addRival(uid: senderUid, rivalUid: user.uid);
          } catch (_) {}
          final updated = localDataSource.getRivalUids(user.uid).toSet()
            ..add(senderUid);
          await localDataSource.saveRivalUids(user.uid, updated.toList());
          await localDataSource.removeDismissedDuelUid(user.uid, senderUid);
        }
      }

      return await getProfileBundle(syncRemote: true);
    } catch (e, stack) {
      return Left(NetworkErrorHandler.handle(e, stack));
    }
  }

  @override
  Future<Either<Failure, ProfileBundleEntity>> cancelFriendRequest(
    String requestId,
  ) async {
    final user = currentUserProvider();
    if (user == null) {
      return const Left(ValidationFailure('Sign in to manage requests'));
    }
    try {
      await remoteDataSource.cancelFriendRequest(requestId: requestId);
      return await getProfileBundle(syncRemote: true);
    } catch (e, stack) {
      return Left(NetworkErrorHandler.handle(e, stack));
    }
  }

  bool _isCustomizationEmpty(ProfileCustomizationLocalData data) {
    return data.bio == null &&
        data.equippedTitleId == null &&
        data.equippedFrameId == null &&
        data.pinnedBadgeIds.isEmpty;
  }

  String _dateKeyFor(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  LeaderboardEntryEntity _entryFromProfile(UserProfileEntity profile) {
    return LeaderboardEntryEntity(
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
      rank: profile.weeklyRank ?? 0,
      isCurrentUser: true,
      bio: profile.bio,
      equippedTitleId: profile.equippedTitleId,
      equippedFrameId: profile.equippedFrameId,
      pinnedBadgeIds: profile.pinnedBadgeIds,
      friendCode: profile.friendCode,
      cheerCount: profile.cheerCount,
      lastWeekRank: profile.lastWeekRank,
    );
  }

  String _clampName(String raw, {required String fallback}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return fallback;
    return trimmed.length > 80 ? trimmed.substring(0, 80) : trimmed;
  }

  String _resolveDisplayName(
    AuthEntity? user, {
    String? customDisplayName,
  }) {
    final custom = customDisplayName?.trim();
    if (custom != null && custom.isNotEmpty) {
      return _clampName(custom, fallback: 'Habit Hero');
    }
    if (user == null) return 'Guest';
    final name = user.displayName?.trim();
    if (name != null && name.isNotEmpty) {
      return _clampName(name, fallback: 'Habit Hero');
    }
    final email = user.email?.trim();
    if (email != null && email.contains('@')) {
      return _clampName(email.split('@').first, fallback: 'Habit Hero');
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

    updated.add(_entryFromProfile(profile));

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

  List<BadgeEntity> _mergeSeedBadges({
    required List<BadgeEntity> localBadges,
    required Map<String, DateTime> cloudDates,
  }) {
    if (cloudDates.isEmpty) return localBadges;

    final merged = <BadgeEntity>[];
    final seenIds = <String>{};

    for (final badge in localBadges) {
      seenIds.add(badge.id);
      final cloudDate = cloudDates[badge.id];
      if (cloudDate != null) {
        final localDate = badge.unlockedAt;
        final earliest =
            (localDate != null && localDate.isBefore(cloudDate))
            ? localDate
            : cloudDate;
        merged.add(badge.copyWith(isUnlocked: true, unlockedAt: earliest));
      } else {
        merged.add(badge);
      }
    }

    for (final entry in cloudDates.entries) {
      if (seenIds.contains(entry.key)) continue;
      merged.add(
        BadgeEntity(
          id: entry.key,
          category: BadgeCategory.milestone,
          rarity: BadgeRarity.common,
          targetValue: 1,
          currentValue: 1,
          isUnlocked: true,
          unlockedAt: entry.value,
        ),
      );
    }

    return merged;
  }

  List<BadgeModel> _collectMissingCloudBadges({
    required List<BadgeEntity> badges,
    required List<BadgeEntity> milestones,
    required Map<String, DateTime> cloudDates,
  }) {
    final toUpload = <String, BadgeModel>{};
    for (final item in [...badges, ...milestones]) {
      if (!item.isUnlocked || item.unlockedAt == null) continue;
      if (cloudDates.containsKey(item.id)) continue;

      final existing = toUpload[item.id];
      if (existing == null ||
          item.unlockedAt!.isBefore(existing.unlockedAt!)) {
        toUpload[item.id] = BadgeModel.fromEntity(item);
      }
    }
    return toUpload.values.toList();
  }
}
