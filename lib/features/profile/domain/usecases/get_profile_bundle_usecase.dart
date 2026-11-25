import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/error/failures.dart';
import '../entities/profile_bundle_entity.dart';
import '../repositories/profile_repository.dart';

class GetProfileBundleUseCase {
  final ProfileRepository repository;

  GetProfileBundleUseCase(this.repository);

  ProfileBundleEntity? getCached() => repository.getCachedProfileBundle();

  Future<Either<Failure, ProfileBundleEntity>> call({
    bool syncRemote = true,
  }) {
    return repository.getProfileBundle(syncRemote: syncRemote);
  }
}
