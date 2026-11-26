import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/error/failures.dart';
import '../entities/profile_bundle_entity.dart';
import '../repositories/profile_repository.dart';

class AddRivalByCodeUseCase {
  final ProfileRepository repository;
  AddRivalByCodeUseCase(this.repository);

  Future<Either<Failure, ProfileBundleEntity>> call(String friendCode) {
    return repository.addRivalByFriendCode(friendCode);
  }
}

class AddRivalByUidUseCase {
  final ProfileRepository repository;
  AddRivalByUidUseCase(this.repository);

  Future<Either<Failure, ProfileBundleEntity>> call(String rivalUid) {
    return repository.addRivalByUid(rivalUid);
  }
}

class RemoveRivalUseCase {
  final ProfileRepository repository;
  RemoveRivalUseCase(this.repository);

  Future<Either<Failure, ProfileBundleEntity>> call(String rivalUid) {
    return repository.removeRival(rivalUid);
  }
}

class SendCheerUseCase {
  final ProfileRepository repository;
  SendCheerUseCase(this.repository);

  Future<Either<Failure, ProfileBundleEntity>> call(String targetUid) {
    return repository.sendCheer(targetUid);
  }
}

class CreateDuelUseCase {
  final ProfileRepository repository;
  CreateDuelUseCase(this.repository);

  Future<Either<Failure, ProfileBundleEntity>> call({
    required String opponentUid,
    required String opponentName,
  }) {
    return repository.createDuel(
      opponentUid: opponentUid,
      opponentName: opponentName,
    );
  }
}

class RespondToDuelUseCase {
  final ProfileRepository repository;
  RespondToDuelUseCase(this.repository);

  Future<Either<Failure, ProfileBundleEntity>> call({
    required String duelId,
    required bool accept,
  }) {
    return repository.respondToDuel(duelId: duelId, accept: accept);
  }
}

class SendFriendRequestUseCase {
  final ProfileRepository repository;
  SendFriendRequestUseCase(this.repository);

  Future<Either<Failure, ProfileBundleEntity>> call(String friendCode) {
    return repository.sendFriendRequest(friendCode);
  }
}

class RespondToFriendRequestUseCase {
  final ProfileRepository repository;
  RespondToFriendRequestUseCase(this.repository);

  Future<Either<Failure, ProfileBundleEntity>> call({
    required String requestId,
    required bool accept,
  }) {
    return repository.respondToFriendRequest(
      requestId: requestId,
      accept: accept,
    );
  }
}

class CancelFriendRequestUseCase {
  final ProfileRepository repository;
  CancelFriendRequestUseCase(this.repository);

  Future<Either<Failure, ProfileBundleEntity>> call(String requestId) {
    return repository.cancelFriendRequest(requestId);
  }
}
