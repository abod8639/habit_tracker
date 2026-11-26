import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/error/failures.dart';
import '../entities/profile_bundle_entity.dart';
import '../repositories/profile_repository.dart';

class UpdateProfileCustomizationUseCase {
  final ProfileRepository repository;

  UpdateProfileCustomizationUseCase(this.repository);

  Future<Either<Failure, ProfileBundleEntity>> call({
    String? displayName,
    String? bio,
    String? equippedTitleId,
    String? equippedFrameId,
    bool resetFrameToAuto = false,
    List<String>? pinnedBadgeIds,
    bool? isPrivate,
  }) {
    return repository.updateProfileCustomization(
      displayName: displayName,
      bio: bio,
      equippedTitleId: equippedTitleId,
      equippedFrameId: equippedFrameId,
      resetFrameToAuto: resetFrameToAuto,
      pinnedBadgeIds: pinnedBadgeIds,
      isPrivate: isPrivate,
    );
  }
}
