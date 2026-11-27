import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/error/network_error_handler.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/auth/domain/entities/auth_entity.dart';
import '../../domain/entities/friend_request_entity.dart';
import '../../domain/entities/profile_bundle_entity.dart';
import '../../domain/entities/profile_customization.dart';
import '../../domain/entities/rival_duel_entity.dart';
import '../datasources/profile_local_datasource.dart';
import '../datasources/profile_remote_datasource.dart';
import '../datasources/profile_score_calculator.dart';
import '../models/duel_model.dart';
import '../models/friend_request_model.dart';
import 'profile_repository_helpers.dart';

typedef RefreshBundleCallback =
    Future<Either<Failure, ProfileBundleEntity>> Function({bool syncRemote});

/// Handles social competition mutations (rivals, cheers, 1v1 duels, friend requests)
/// with [NetworkErrorHandler] guarding and clean separation from bundle sync.
class ProfileSocialDelegate {
  final ProfileLocalDataSource localDataSource;
  final ProfileRemoteDataSource remoteDataSource;
  final AuthEntity? Function() currentUserProvider;
  final RefreshBundleCallback refreshBundle;

  ProfileSocialDelegate({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.currentUserProvider,
    required this.refreshBundle,
  });

  Future<Either<Failure, ProfileBundleEntity>> addRivalByFriendCode(
    String friendCode,
  ) async {
    final user = currentUserProvider();
    if (user == null) {
      return const Left(
        ValidationFailure('Sign in to add rivals by friend code'),
      );
    }

    final normalized = ProfileRepositoryHelpers.normalizeFriendCode(friendCode);
    if (normalized.isEmpty) {
      return const Left(ValidationFailure('Please enter a friend code'));
    }
    if (normalized == ProfileCustomization.friendCodeForUid(user.uid)) {
      return const Left(
        ValidationFailure('You cannot add your own friend code'),
      );
    }

    return NetworkErrorHandler.guard(() async {
      final weekKey = ProfileScoreCalculator.weekKeyFor(DateTime.now());
      final found = await remoteDataSource.fetchProfileByFriendCode(
        friendCode: normalized,
        weekKey: weekKey,
        currentUid: user.uid,
      );
      if (found == null) {
        throw const ValidationFailure('No player found with that friend code');
      }
      if (found.uid == user.uid) {
        throw const ValidationFailure('You cannot add yourself as a rival');
      }
      final result = await addRivalByUid(found.uid);
      return result.fold((f) => throw f, (bundle) => bundle);
    });
  }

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

    return NetworkErrorHandler.guard(() async {
      await remoteDataSource.addRival(uid: user.uid, rivalUid: target);
      final updated = localDataSource.getRivalUids(user.uid).toSet()
        ..add(target);
      await localDataSource.saveRivalUids(user.uid, updated.toList());
      await localDataSource.removeDismissedDuelUid(user.uid, target);
      final result = await refreshBundle(syncRemote: true);
      return result.fold((f) => throw f, (bundle) => bundle);
    });
  }

  Future<Either<Failure, ProfileBundleEntity>> removeRival(
    String rivalUid,
  ) async {
    final user = currentUserProvider();
    if (user == null) {
      return const Left(ValidationFailure('Sign in to manage rivals'));
    }
    return NetworkErrorHandler.guard(() async {
      await remoteDataSource.removeRival(uid: user.uid, rivalUid: rivalUid);
      final updated = localDataSource
          .getRivalUids(user.uid)
          .where((id) => id != rivalUid)
          .toList();
      await localDataSource.saveRivalUids(user.uid, updated);
      await localDataSource.addDismissedDuelUid(user.uid, rivalUid);
      final result = await refreshBundle(syncRemote: true);
      return result.fold((f) => throw f, (bundle) => bundle);
    });
  }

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
    final dateKey = ProfileRepositoryHelpers.dateKeyFor(DateTime.now());
    final alreadyCheered = localDataSource
        .getCheeredTodayUids(user.uid, dateKey)
        .contains(targetUid);
    if (alreadyCheered) {
      return const Left(
        ValidationFailure('You already cheered this player today'),
      );
    }

    return NetworkErrorHandler.guard(() async {
      final remoteAlready = await remoteDataSource.hasCheeredToday(
        targetUid: targetUid,
        senderUid: user.uid,
        dateKey: dateKey,
      );
      if (remoteAlready) {
        await localDataSource.markCheeredToday(user.uid, dateKey, targetUid);
        final result = await refreshBundle(syncRemote: true);
        return result.fold((f) => throw f, (bundle) => bundle);
      }

      await remoteDataSource.sendDailyCheer(
        targetUid: targetUid,
        senderUid: user.uid,
        dateKey: dateKey,
      );
      await localDataSource.markCheeredToday(user.uid, dateKey, targetUid);
      final result = await refreshBundle(syncRemote: true);
      return result.fold((f) => throw f, (bundle) => bundle);
    });
  }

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

    return NetworkErrorHandler.guard(() async {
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
        throw const ValidationFailure(
          'A duel with this player already exists this week',
        );
      }

      final cached = localDataSource.getCachedProfileBundle()?.toEntity();
      final rawMyName =
          (cached?.profile.uid == user.uid
              ? cached?.profile.displayName
              : null) ??
          localDataSource.getCustomDisplayName(user.uid) ??
          user.displayName ??
          'Habit Hero';
      final safeMyName = ProfileRepositoryHelpers.clampName(
        rawMyName,
        fallback: 'Habit Hero',
      );
      final safeOpponentName = ProfileRepositoryHelpers.clampName(
        opponentName,
        fallback: 'Opponent',
      );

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
      final result = await refreshBundle(syncRemote: true);
      return result.fold((f) => throw f, (bundle) => bundle);
    });
  }

  Future<Either<Failure, ProfileBundleEntity>> respondToDuel({
    required String duelId,
    required bool accept,
  }) async {
    final user = currentUserProvider();
    if (user == null) {
      return const Left(ValidationFailure('Sign in to respond to duels'));
    }
    return NetworkErrorHandler.guard(() async {
      await remoteDataSource.respondToDuel(
        duelId: duelId,
        status: accept ? DuelStatus.active : DuelStatus.declined,
      );
      final result = await refreshBundle(syncRemote: true);
      return result.fold((f) => throw f, (bundle) => bundle);
    });
  }

  Future<Either<Failure, ProfileBundleEntity>> sendFriendRequest(
    String friendCode,
  ) async {
    final user = currentUserProvider();
    if (user == null) {
      return const Left(
        ValidationFailure('Sign in to send friend requests'),
      );
    }
    final normalized = ProfileRepositoryHelpers.normalizeFriendCode(friendCode);
    if (normalized.isEmpty) {
      return const Left(ValidationFailure('Please enter a friend code'));
    }
    if (normalized == ProfileCustomization.friendCodeForUid(user.uid)) {
      return const Left(
        ValidationFailure('You cannot send a friend request to yourself'),
      );
    }

    return NetworkErrorHandler.guard(() async {
      final weekKey = ProfileScoreCalculator.weekKeyFor(DateTime.now());
      final found = await remoteDataSource.fetchProfileByFriendCode(
        friendCode: normalized,
        weekKey: weekKey,
        currentUid: user.uid,
      );
      if (found == null) {
        throw const ValidationFailure('No player found with that friend code');
      }
      if (found.uid == user.uid) {
        throw const ValidationFailure(
          'You cannot send a friend request to yourself',
        );
      }

      final existingRivals = localDataSource.getRivalUids(user.uid);
      if (existingRivals.contains(found.uid)) {
        throw const ValidationFailure(
          'This player is already in your rivals list',
        );
      }

      final cached = localDataSource.getCachedProfileBundle()?.toEntity();
      final myName = ProfileRepositoryHelpers.clampName(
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
        targetName: ProfileRepositoryHelpers.clampName(
          found.displayName,
          fallback: 'User',
        ),
        targetFriendCode:
            found.friendCode ?? ProfileCustomization.friendCodeForUid(found.uid),
        status: FriendRequestStatus.pending,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await remoteDataSource.sendFriendRequest(req);
      final result = await refreshBundle(syncRemote: true);
      return result.fold((f) => throw f, (bundle) => bundle);
    });
  }

  Future<Either<Failure, ProfileBundleEntity>> respondToFriendRequest({
    required String requestId,
    required bool accept,
  }) async {
    final user = currentUserProvider();
    if (user == null) {
      return const Left(ValidationFailure('Sign in to respond to requests'));
    }
    return NetworkErrorHandler.guard(() async {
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
          } catch (e, stack) {
            AppLogger.warning(
              'Reciprocal rival add failed: $e',
              tag: 'ProfileSocialDelegate',
              error: e,
              stackTrace: stack,
            );
          }
          final updated = localDataSource.getRivalUids(user.uid).toSet()
            ..add(senderUid);
          await localDataSource.saveRivalUids(user.uid, updated.toList());
          await localDataSource.removeDismissedDuelUid(user.uid, senderUid);
        }
      }

      final result = await refreshBundle(syncRemote: true);
      return result.fold((f) => throw f, (bundle) => bundle);
    });
  }

  Future<Either<Failure, ProfileBundleEntity>> cancelFriendRequest(
    String requestId,
  ) async {
    final user = currentUserProvider();
    if (user == null) {
      return const Left(ValidationFailure('Sign in to manage requests'));
    }
    return NetworkErrorHandler.guard(() async {
      await remoteDataSource.cancelFriendRequest(requestId: requestId);
      final result = await refreshBundle(syncRemote: true);
      return result.fold((f) => throw f, (bundle) => bundle);
    });
  }
}
