import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/error/failures.dart';
import '../entities/leaderboard_entry_entity.dart';
import '../entities/profile_bundle_entity.dart';

abstract class ProfileRepository {
  ProfileBundleEntity? getCachedProfileBundle();

  Future<Either<Failure, ProfileBundleEntity>> getProfileBundle({
    bool syncRemote = true,
  });

  Future<Either<Failure, List<LeaderboardEntryEntity>>> getLeaderboard({
    bool weekly = true,
    int limit = 30,
  });

  Future<Either<Failure, ProfileBundleEntity>> updateDisplayName(
    String displayName,
  );
}
