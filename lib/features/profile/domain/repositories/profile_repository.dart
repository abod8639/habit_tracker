import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/error/failures.dart';
import '../entities/friend_request_entity.dart';
import '../entities/leaderboard_entry_entity.dart';
import '../entities/league_tier.dart';
import '../entities/profile_bundle_entity.dart';
import '../entities/rival_duel_entity.dart';

class SocialAlertSnapshot {
  final bool friendRequestsInitialized;
  final bool duelsInitialized;
  final String? weekKey;
  final Set<String> seenFriendRequestIds;
  final Map<String, String> seenDuelStatuses;
  final Map<String, bool> duelOpponentLeadingState;

  const SocialAlertSnapshot({
    this.friendRequestsInitialized = false,
    this.duelsInitialized = false,
    this.weekKey,
    this.seenFriendRequestIds = const {},
    this.seenDuelStatuses = const {},
    this.duelOpponentLeadingState = const {},
  });

  SocialAlertSnapshot copyWith({
    bool? friendRequestsInitialized,
    bool? duelsInitialized,
    String? weekKey,
    Set<String>? seenFriendRequestIds,
    Map<String, String>? seenDuelStatuses,
    Map<String, bool>? duelOpponentLeadingState,
  }) {
    return SocialAlertSnapshot(
      friendRequestsInitialized:
          friendRequestsInitialized ?? this.friendRequestsInitialized,
      duelsInitialized: duelsInitialized ?? this.duelsInitialized,
      weekKey: weekKey ?? this.weekKey,
      seenFriendRequestIds: seenFriendRequestIds ?? this.seenFriendRequestIds,
      seenDuelStatuses: seenDuelStatuses ?? this.seenDuelStatuses,
      duelOpponentLeadingState:
          duelOpponentLeadingState ?? this.duelOpponentLeadingState,
    );
  }
}

abstract class ProfileRepository {
  ProfileBundleEntity? getCachedProfileBundle();

  Future<Either<Failure, ProfileBundleEntity>> getProfileBundle({
    bool syncRemote = true,
  });

  Future<Either<Failure, List<LeaderboardEntryEntity>>> getLeaderboard({
    bool weekly = true,
    LeagueTier? league,
    int limit = 30,
  });

  Future<Either<Failure, ProfileBundleEntity>> updateDisplayName(
    String displayName,
  );

  Future<Either<Failure, ProfileBundleEntity>> updateProfileCustomization({
    String? displayName,
    String? bio,
    String? equippedTitleId,
    String? equippedFrameId,
    bool resetFrameToAuto = false,
    List<String>? pinnedBadgeIds,
    bool? isPrivate,
  });

  Future<Either<Failure, ProfileBundleEntity>> addRivalByFriendCode(
    String friendCode,
  );

  Future<Either<Failure, ProfileBundleEntity>> addRivalByUid(String rivalUid);

  Future<Either<Failure, ProfileBundleEntity>> removeRival(String rivalUid);

  Future<Either<Failure, ProfileBundleEntity>> sendCheer(String targetUid);

  Future<Either<Failure, ProfileBundleEntity>> createDuel({
    required String opponentUid,
    required String opponentName,
  });

  Future<Either<Failure, ProfileBundleEntity>> respondToDuel({
    required String duelId,
    required bool accept,
  });

  Future<Either<Failure, ProfileBundleEntity>> sendFriendRequest(
    String friendCode,
  );

  Future<Either<Failure, ProfileBundleEntity>> respondToFriendRequest({
    required String requestId,
    required bool accept,
  });

  Future<Either<Failure, ProfileBundleEntity>> cancelFriendRequest(
    String requestId,
  );

  Stream<List<FriendRequestEntity>> watchIncomingFriendRequests(String uid);

  Stream<List<DuelEntity>> watchDuelsForUser({
    required String uid,
    required String weekKey,
  });

  Stream<LeaderboardEntryEntity?> watchPublicProfile({
    required String uid,
    required String weekKey,
    String? currentUid,
  });

  SocialAlertSnapshot getSocialAlertSnapshot(String uid);

  Future<void> saveSocialAlertSnapshot(
    String uid,
    SocialAlertSnapshot snapshot,
  );
}
