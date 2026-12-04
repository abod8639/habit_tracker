import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/error/network_error_handler.dart';
import 'package:habit_tracker/features/auth/presentation/providers/auth_providers.dart';
import 'package:habit_tracker/features/home/presentation/providers/habit_providers.dart';
import '../../domain/entities/league_tier.dart';
import '../../domain/entities/profile_bundle_entity.dart';
import '../../domain/entities/profile_customization.dart';
import 'profile_providers.dart';

class ProfileNotifier extends AsyncNotifier<ProfileState> {
  static const Duration cloudSyncDebounce = Duration(seconds: 2);

  bool _isDisposed = false;
  Future<void>? _activeRefresh;
  bool _needsFollowUpRefresh = false;
  Timer? _cloudSyncTimer;

  /// Keyed in-flight guard preventing duplicate concurrent mutations
  /// (e.g., rapid double-taps on cheer, duel, friend request, or save).
  final Set<String> _inFlightMutations = <String>{};

  bool isMutationInFlight(String key) => _inFlightMutations.contains(key);

  @override
  FutureOr<ProfileState> build() {
    _isDisposed = false;
    _needsFollowUpRefresh = false;
    _inFlightMutations.clear();

    ref.onDispose(() {
      _isDisposed = true;
      _activeRefresh = null;
      _needsFollowUpRefresh = false;
      _inFlightMutations.clear();
      _cloudSyncTimer?.cancel();
      _cloudSyncTimer = null;
    });

    // Reactively recalculate local XP, level, and badges when habits change,
    // then sync the updated public score to Firestore after a short debounce.
    ref.listen(habitNotifierProvider, (previous, next) {
      if (previous?.habits != next.habits ||
          previous?.heatmapDateSet != next.heatmapDateSet) {
        unawaited(refreshProfile(syncRemote: false));
        _scheduleCloudSync();
      }
    });

    // Re-sync when auth user signs in or out
    ref.listen(authNotifierProvider, (previous, next) {
      final prevUid = previous?.value?.currentUser?.uid;
      final nextUid = next.value?.currentUser?.uid;
      if (prevUid != nextUid) {
        unawaited(refreshProfile(syncRemote: true));
      }
    });

    final useCase = ref.read(getProfileBundleUseCaseProvider);
    final cached = useCase.getCached();
    if (cached != null) {
      Future<void>(() {
        if (!_isDisposed) {
          unawaited(refreshProfile(syncRemote: true));
        }
      });
      return ProfileState(bundle: cached, isLoading: false);
    }

    return _loadInitial();
  }

  Future<ProfileState> _loadInitial() async {
    final useCase = ref.read(getProfileBundleUseCaseProvider);
    final result = await useCase(syncRemote: false);
    if (!_isDisposed) {
      // Schedule cloud refresh on the event queue so build() finishes setting
      // the local bundle in state before refreshProfile reads state.value.
      Future<void>(() {
        if (!_isDisposed) {
          unawaited(refreshProfile(syncRemote: true));
        }
      });
    }
    return result.fold(
      (failure) => ProfileState(activeFailure: failure, isLoading: false),
      (bundle) => ProfileState(bundle: bundle, isLoading: false),
    );
  }

  Future<void> refreshProfile({bool syncRemote = true}) async {
    if (_isDisposed || !state.hasValue) return;
    if (_activeRefresh != null) {
      _needsFollowUpRefresh = true;
      return _activeRefresh;
    }

    final completer = Completer<void>();
    _activeRefresh = completer.future;

    try {
      final current = state.value ?? const ProfileState();
      if (current.bundle == null) {
        state = AsyncData(current.copyWith(isLoading: true, clearFailure: true));
      }

      final useCase = ref.read(getProfileBundleUseCaseProvider);
      final result = await useCase(syncRemote: syncRemote);
      if (_isDisposed) return;

      result.fold(
        (failure) {
          final latest = state.value ?? const ProfileState();
          state = AsyncData(
            latest.copyWith(isLoading: false, activeFailure: failure),
          );
        },
        (bundle) {
          final latest = state.value ?? const ProfileState();
          final celebration = _detectCelebration(latest.bundle, bundle);
          state = AsyncData(
            latest.copyWith(
              bundle: bundle,
              isLoading: false,
              clearFailure: true,
              pendingCelebration: celebration,
            ),
          );
        },
      );
    } catch (e, stack) {
      if (!_isDisposed) {
        final failure = NetworkErrorHandler.handle(e, stack);
        final latest = state.value ?? const ProfileState();
        state = AsyncData(
          latest.copyWith(isLoading: false, activeFailure: failure),
        );
      }
    } finally {
      _activeRefresh = null;
      if (!completer.isCompleted) completer.complete();
      if (_needsFollowUpRefresh && !_isDisposed) {
        _needsFollowUpRefresh = false;
        unawaited(refreshProfile(syncRemote: false));
      }
    }
  }

  void selectLeaderboardTab(int index) {
    final current = state.value;
    if (current == null || current.selectedLeaderboardTab == index) return;
    state = AsyncData(current.copyWith(selectedLeaderboardTab: index));
  }

  void _scheduleCloudSync() {
    if (_isDisposed) return;
    final user = ref.read(authNotifierProvider).value?.currentUser;
    if (user == null) return;

    _cloudSyncTimer?.cancel();
    _cloudSyncTimer = Timer(cloudSyncDebounce, () {
      if (!_isDisposed) {
        unawaited(refreshProfile(syncRemote: true));
      }
    });
  }

  void clearActiveFailure() {
    final current = state.value;
    if (current == null || !current.hasError) return;
    state = AsyncData(current.copyWith(clearFailure: true));
  }

  void clearPendingCelebration() {
    final current = state.value;
    if (current == null || current.pendingCelebration == null) return;
    state = AsyncData(current.copyWith(clearCelebration: true));
  }

  Future<bool> updateDisplayName(String displayName) {
    return _applyBundleMutation(
      'updateDisplayName',
      () => ref.read(updateDisplayNameUseCaseProvider)(displayName),
    );
  }

  Future<bool> updateCustomization({
    String? displayName,
    String? bio,
    String? equippedTitleId,
    String? equippedFrameId,
    bool resetFrameToAuto = false,
    List<String>? pinnedBadgeIds,
    bool? isPrivate,
  }) {
    return _applyBundleMutation(
      'updateCustomization',
      () => ref.read(updateProfileCustomizationUseCaseProvider)(
        displayName: displayName,
        bio: bio,
        equippedTitleId: equippedTitleId,
        equippedFrameId: equippedFrameId,
        resetFrameToAuto: resetFrameToAuto,
        pinnedBadgeIds: pinnedBadgeIds,
        isPrivate: isPrivate,
      ),
    );
  }

  Future<bool> addRivalByCode(String friendCode) {
    return _applyBundleMutation(
      'addRivalByCode',
      () => ref.read(addRivalByCodeUseCaseProvider)(friendCode),
    );
  }

  /// Adds a rival by friend code and returns `null` on success or an error
  /// message string on failure (for inline dialog feedback).
  Future<String?> addRivalByCodeWithError(String friendCode) async {
    const key = 'addRivalByCode';
    if (_isDisposed || _inFlightMutations.contains(key)) return null;
    _inFlightMutations.add(key);

    try {
      final result = await ref.read(addRivalByCodeUseCaseProvider)(friendCode);
      if (_isDisposed) return null;

      return result.fold<String?>(
        (failure) => failure.toMessage(),
        (bundle) {
          final latest = state.value ?? const ProfileState();
          state = AsyncData(
            latest.copyWith(
              bundle: bundle,
              isLoading: false,
              clearFailure: true,
            ),
          );
          return null;
        },
      );
    } finally {
      _inFlightMutations.remove(key);
    }
  }

  Future<bool> addRivalByUid(String rivalUid) {
    return _applyBundleMutation(
      'addRivalByUid:$rivalUid',
      () => ref.read(addRivalByUidUseCaseProvider)(rivalUid),
    );
  }

  Future<bool> removeRival(String rivalUid) {
    return _applyBundleMutation(
      'removeRival:$rivalUid',
      () => ref.read(removeRivalUseCaseProvider)(rivalUid),
    );
  }

  Future<bool> sendCheer(String targetUid) {
    return _applyBundleMutation(
      'sendCheer:$targetUid',
      () => ref.read(sendCheerUseCaseProvider)(targetUid),
    );
  }

  Future<bool> createDuel({
    required String opponentUid,
    required String opponentName,
  }) {
    return _applyBundleMutation(
      'createDuel:$opponentUid',
      () => ref.read(createDuelUseCaseProvider)(
        opponentUid: opponentUid,
        opponentName: opponentName,
      ),
    );
  }

  Future<bool> respondToDuel({
    required String duelId,
    required bool accept,
  }) {
    return _applyBundleMutation(
      'respondToDuel:$duelId',
      () => ref.read(respondToDuelUseCaseProvider)(
        duelId: duelId,
        accept: accept,
      ),
    );
  }

  Future<bool> sendFriendRequest(String friendCode) {
    return _applyBundleMutation(
      'sendFriendRequest',
      () => ref.read(sendFriendRequestUseCaseProvider)(friendCode),
    );
  }

  Future<String?> sendFriendRequestWithError(String friendCode) async {
    const key = 'sendFriendRequest';
    if (_isDisposed || _inFlightMutations.contains(key)) return null;
    _inFlightMutations.add(key);

    try {
      final result = await ref.read(sendFriendRequestUseCaseProvider)(
        friendCode,
      );
      if (_isDisposed) return null;

      return result.fold<String?>(
        (failure) => failure.toMessage(),
        (bundle) {
          final latest = state.value ?? const ProfileState();
          state = AsyncData(
            latest.copyWith(
              bundle: bundle,
              isLoading: false,
              clearFailure: true,
            ),
          );
          return null;
        },
      );
    } finally {
      _inFlightMutations.remove(key);
    }
  }

  Future<bool> respondToFriendRequest({
    required String requestId,
    required bool accept,
  }) {
    return _applyBundleMutation(
      'respondToFriendRequest:$requestId',
      () => ref.read(respondToFriendRequestUseCaseProvider)(
        requestId: requestId,
        accept: accept,
      ),
    );
  }

  Future<bool> cancelFriendRequest(String requestId) {
    return _applyBundleMutation(
      'cancelFriendRequest:$requestId',
      () => ref.read(cancelFriendRequestUseCaseProvider)(requestId),
    );
  }

  Future<bool> _applyBundleMutation(
    String mutationKey,
    Future<Either<Failure, ProfileBundleEntity>> Function() action,
  ) async {
    if (_isDisposed || _inFlightMutations.contains(mutationKey)) return false;
    _inFlightMutations.add(mutationKey);

    try {
      final current = state.value;
      if (current != null) {
        state = AsyncData(current.copyWith(isMutating: true));
      }

      final result = await action();
      if (_isDisposed) return false;

      return result.fold<bool>(
        (failure) {
          final latest = state.value ?? const ProfileState();
          state = AsyncData(
            latest.copyWith(isMutating: false, activeFailure: failure),
          );
          return false;
        },
        (bundle) {
          final latest = state.value ?? const ProfileState();
          state = AsyncData(
            latest.copyWith(
              bundle: bundle,
              isLoading: false,
              isMutating: false,
              clearFailure: true,
            ),
          );
          return true;
        },
      );
    } finally {
      _inFlightMutations.remove(mutationKey);
    }
  }

  ProfileCelebrationEvent? _detectCelebration(
    ProfileBundleEntity? previous,
    ProfileBundleEntity next,
  ) {
    if (previous == null) return null;
    if (previous.profile.uid != next.profile.uid) return null;

    final int xpDelta = next.profile.totalXp - previous.profile.totalXp;
    final int? newLevel = next.profile.level > previous.profile.level
        ? next.profile.level
        : null;

    final LeagueTier? promotedLeague =
        next.profile.league.index > previous.profile.league.index
        ? next.profile.league
        : null;

    final int? rankImprovedTo =
        (previous.profile.weeklyRank != null &&
            next.profile.weeklyRank != null &&
            next.profile.weeklyRank! < previous.profile.weeklyRank!)
        ? next.profile.weeklyRank
        : null;

    final int? newBestStreak =
        (previous.profile.bestStreak > 0 &&
            next.profile.bestStreak > previous.profile.bestStreak)
        ? next.profile.bestStreak
        : null;

    final previouslyUnlocked = previous.profile.badges
        .where((b) => b.isUnlocked)
        .map((b) => b.id)
        .toSet();
    final newlyUnlocked = next.profile.badges
        .where((b) => b.isUnlocked && !previouslyUnlocked.contains(b.id))
        .toList();

    final String? badgeId = newlyUnlocked.isNotEmpty
        ? newlyUnlocked.first.id
        : null;

    final prevUnlockedFrames = ProfileCustomization.unlockedFramesForProfile(
      previous.profile,
    ).map((f) => f.id).toSet();
    final newlyUnlockedFrames = ProfileCustomization.unlockedFramesForProfile(
      next.profile,
    ).where((f) => !prevUnlockedFrames.contains(f.id)).toList();
    newlyUnlockedFrames.sort((a, b) => b.tierOrder.compareTo(a.tierOrder));
    final String? frameId = newlyUnlockedFrames.isNotEmpty
        ? newlyUnlockedFrames.first.id
        : null;

    if (xpDelta <= 0 &&
        newLevel == null &&
        badgeId == null &&
        frameId == null &&
        promotedLeague == null &&
        rankImprovedTo == null &&
        newBestStreak == null) {
      return null;
    }

    return ProfileCelebrationEvent(
      xpGained: xpDelta > 0 ? xpDelta : 0,
      totalXp: next.profile.totalXp,
      currentLevel: next.profile.level,
      newLevel: newLevel,
      unlockedBadgeId: badgeId,
      unlockedFrameId: frameId,
      promotedLeague: promotedLeague,
      rankImprovedTo: rankImprovedTo,
      newBestStreak: newBestStreak,
      timestamp: DateTime.now(),
    );
  }
}
