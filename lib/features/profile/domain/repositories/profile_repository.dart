import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/error/failures.dart';
import '../entities/leaderboard_entry_entity.dart';
import '../entities/league_tier.dart';
import '../entities/profile_bundle_entity.dart';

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
}
