import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/error/failures.dart';
import '../entities/profile_bundle_entity.dart';
import '../repositories/profile_repository.dart';

class UpdateDisplayNameUseCase {
  final ProfileRepository repository;

  UpdateDisplayNameUseCase(this.repository);

  Future<Either<Failure, ProfileBundleEntity>> call(String displayName) {
    return repository.updateDisplayName(displayName);
  }
}
