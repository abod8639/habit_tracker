import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/error/failures.dart';
import '../entities/leaderboard_entry_entity.dart';
import '../repositories/profile_repository.dart';

class GetLeaderboardUseCase {
  final ProfileRepository repository;

  GetLeaderboardUseCase(this.repository);

  Future<Either<Failure, List<LeaderboardEntryEntity>>> call({
    bool weekly = true,
    int limit = 30,
  }) {
    return repository.getLeaderboard(weekly: weekly, limit: limit);
  }
}
