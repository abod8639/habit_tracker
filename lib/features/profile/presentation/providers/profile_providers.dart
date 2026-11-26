import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/error/network_error_handler.dart';
import 'package:habit_tracker/core/providers/core_providers.dart';
import 'package:habit_tracker/features/auth/presentation/providers/auth_providers.dart';
import 'package:habit_tracker/features/home/presentation/providers/habit_providers.dart';
import '../../data/datasources/profile_local_datasource.dart';
import '../../data/datasources/profile_remote_datasource.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/entities/leaderboard_entry_entity.dart';
import '../../domain/entities/league_tier.dart';
import '../../domain/entities/profile_bundle_entity.dart';
import '../../domain/entities/profile_customization.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/usecases/get_leaderboard_usecase.dart';
import '../../domain/usecases/get_profile_bundle_usecase.dart';
import '../../domain/usecases/social_competition_usecases.dart';
import '../../domain/usecases/update_display_name_usecase.dart';
import '../../domain/usecases/update_profile_customization_usecase.dart';

final profileLocalDataSourceProvider = Provider<ProfileLocalDataSource>((ref) {
  final storage = ref.watch(keyValueStorageProvider);
  return ProfileLocalDataSourceImpl(storage: storage);
});

final profileRemoteDataSourceProvider = Provider<ProfileRemoteDataSource>((
  ref,
) {
  return ProfileRemoteDataSourceImpl();
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final localDataSource = ref.watch(profileLocalDataSourceProvider);
  final remoteDataSource = ref.watch(profileRemoteDataSourceProvider);
  final habitRepository = ref.watch(habitRepositoryProvider);

  return ProfileRepositoryImpl(
    localDataSource: localDataSource,
    remoteDataSource: remoteDataSource,
    habitRepository: habitRepository,
    currentUserProvider: () => ref.read(authNotifierProvider).value?.currentUser,
  );
});

final getProfileBundleUseCaseProvider = Provider<GetProfileBundleUseCase>((
  ref,
) {
  return GetProfileBundleUseCase(ref.watch(profileRepositoryProvider));
});

final getLeaderboardUseCaseProvider = Provider<GetLeaderboardUseCase>((ref) {
  return GetLeaderboardUseCase(ref.watch(profileRepositoryProvider));
});

final updateDisplayNameUseCaseProvider = Provider<UpdateDisplayNameUseCase>((
  ref,
) {
  return UpdateDisplayNameUseCase(ref.watch(profileRepositoryProvider));
});

final updateProfileCustomizationUseCaseProvider =
    Provider<UpdateProfileCustomizationUseCase>((ref) {
      return UpdateProfileCustomizationUseCase(
        ref.watch(profileRepositoryProvider),
      );
    });

final addRivalByCodeUseCaseProvider = Provider<AddRivalByCodeUseCase>((ref) {
  return AddRivalByCodeUseCase(ref.watch(profileRepositoryProvider));
});

final addRivalByUidUseCaseProvider = Provider<AddRivalByUidUseCase>((ref) {
  return AddRivalByUidUseCase(ref.watch(profileRepositoryProvider));
});

final removeRivalUseCaseProvider = Provider<RemoveRivalUseCase>((ref) {
  return RemoveRivalUseCase(ref.watch(profileRepositoryProvider));
});

final sendCheerUseCaseProvider = Provider<SendCheerUseCase>((ref) {
  return SendCheerUseCase(ref.watch(profileRepositoryProvider));
});

final createDuelUseCaseProvider = Provider<CreateDuelUseCase>((ref) {
  return CreateDuelUseCase(ref.watch(profileRepositoryProvider));
});

final respondToDuelUseCaseProvider = Provider<RespondToDuelUseCase>((ref) {
  return RespondToDuelUseCase(ref.watch(profileRepositoryProvider));
});

final sendFriendRequestUseCaseProvider =
    Provider<SendFriendRequestUseCase>((ref) {
  return SendFriendRequestUseCase(ref.watch(profileRepositoryProvider));
});

final respondToFriendRequestUseCaseProvider =
    Provider<RespondToFriendRequestUseCase>((ref) {
  return RespondToFriendRequestUseCase(ref.watch(profileRepositoryProvider));
});

final cancelFriendRequestUseCaseProvider =
    Provider<CancelFriendRequestUseCase>((ref) {
  return CancelFriendRequestUseCase(ref.watch(profileRepositoryProvider));
});

class ProfileCelebrationEvent {
  final int xpGained;
  final int totalXp;
  final int currentLevel;
  final int? newLevel;
  final String? unlockedBadgeId;
  final String? unlockedFrameId;
  final LeagueTier? promotedLeague;
  final int? rankImprovedTo;
  final int? newBestStreak;
  final DateTime timestamp;

  const ProfileCelebrationEvent({
    this.xpGained = 0,
    this.totalXp = 0,
    this.currentLevel = 1,
    this.newLevel,
    this.unlockedBadgeId,
    this.unlockedFrameId,
    this.promotedLeague,
    this.rankImprovedTo,
    this.newBestStreak,
    required this.timestamp,
  });
}

class NextRivalChallenge {
  final LeaderboardEntryEntity rival;
  final int xpGap;
  final int targetRank;

  const NextRivalChallenge({
    required this.rival,
    required this.xpGap,
    required this.targetRank,
  });
}

class ProfileState {
  final ProfileBundleEntity? bundle;
  /// 0 = Weekly, 1 = My League, 2 = All-Time, 3 = Rivals
  final int selectedLeaderboardTab;
  final bool isLoading;
  final Failure? activeFailure;
  final ProfileCelebrationEvent? pendingCelebration;

  const ProfileState({
    this.bundle,
    this.selectedLeaderboardTab = 0,
    this.isLoading = false,
    this.activeFailure,
    this.pendingCelebration,
  });

  bool get hasError => activeFailure != null;

  bool get isWeeklyScoreTab => selectedLeaderboardTab != 2;

  List<LeaderboardEntryEntity> get activeLeaderboard {
    final currentBundle = bundle;
    if (currentBundle == null) return const [];
    switch (selectedLeaderboardTab) {
      case 1:
        return currentBundle.leagueLeaderboard;
      case 2:
        return currentBundle.allTimeLeaderboard;
      case 3:
        return currentBundle.rivalsLeaderboard;
      default:
        return currentBundle.weeklyLeaderboard;
    }
  }

  /// Strictly sorted Top 10 participants for the active leaderboard mode.
  List<LeaderboardEntryEntity> get topTenLeaderboard {
    return activeLeaderboard.take(10).toList();
  }

  /// Current user's entry when ranked outside the Top 10.
  LeaderboardEntryEntity? get currentUserOutsideTopTen {
    final board = activeLeaderboard;
    final idx = board.indexWhere((e) => e.isCurrentUser);
    if (idx < 10) return null;
    return board[idx];
  }

  /// Returns the competitor immediately ahead of the current user on the weekly board.
  NextRivalChallenge? get nextWeeklyRival {
    final currentBundle = bundle;
    if (currentBundle == null) return null;
    final board = currentBundle.weeklyLeaderboard;
    final myIdx = board.indexWhere((e) => e.isCurrentUser);
    if (myIdx <= 0) return null;
    final ahead = board[myIdx - 1];
    final me = board[myIdx];
    final gap = (ahead.weeklyXp - me.weeklyXp) + 1;
    return NextRivalChallenge(
      rival: ahead,
      xpGap: gap > 0 ? gap : 1,
      targetRank: ahead.rank,
    );
  }

  ProfileState copyWith({
    ProfileBundleEntity? bundle,
    int? selectedLeaderboardTab,
    bool? isLoading,
    Failure? activeFailure,
    bool clearFailure = false,
    ProfileCelebrationEvent? pendingCelebration,
    bool clearCelebration = false,
  }) {
    return ProfileState(
      bundle: bundle ?? this.bundle,
      selectedLeaderboardTab:
          selectedLeaderboardTab ?? this.selectedLeaderboardTab,
      isLoading: isLoading ?? this.isLoading,
      activeFailure: clearFailure
          ? null
          : (activeFailure ?? this.activeFailure),
      pendingCelebration: clearCelebration
          ? null
          : (pendingCelebration ?? this.pendingCelebration),
    );
  }
}

class ProfileNotifier extends AsyncNotifier<ProfileState> {
  static const Duration cloudSyncDebounce = Duration(seconds: 2);

  bool _isDisposed = false;
  Future<void>? _activeRefresh;
  bool _needsFollowUpRefresh = false;
  Timer? _cloudSyncTimer;

  @override
  FutureOr<ProfileState> build() {
    _isDisposed = false;
    _needsFollowUpRefresh = false;
    ref.onDispose(() {
      _isDisposed = true;
      _activeRefresh = null;
      _needsFollowUpRefresh = false;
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
      unawaited(refreshProfile(syncRemote: true));
      return ProfileState(bundle: cached, isLoading: false);
    }

    return _loadInitial();
  }

  Future<ProfileState> _loadInitial() async {
    final useCase = ref.read(getProfileBundleUseCaseProvider);
    final result = await useCase(syncRemote: true);
    return result.fold(
      (failure) => ProfileState(activeFailure: failure, isLoading: false),
      (bundle) => ProfileState(bundle: bundle, isLoading: false),
    );
  }

  Future<void> refreshProfile({bool syncRemote = true}) async {
    if (_isDisposed) return;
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
      () => ref.read(addRivalByCodeUseCaseProvider)(friendCode),
    );
  }

  /// Adds a rival by friend code and returns `null` on success or an error
  /// message string on failure (for inline dialog feedback).
  Future<String?> addRivalByCodeWithError(String friendCode) async {
    if (_isDisposed) return null;
    final result = await ref.read(addRivalByCodeUseCaseProvider)(friendCode);
    if (_isDisposed) return null;

    return result.fold(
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
  }

  Future<bool> addRivalByUid(String rivalUid) {
    return _applyBundleMutation(
      () => ref.read(addRivalByUidUseCaseProvider)(rivalUid),
    );
  }

  Future<bool> removeRival(String rivalUid) {
    return _applyBundleMutation(
      () => ref.read(removeRivalUseCaseProvider)(rivalUid),
    );
  }

  Future<bool> sendCheer(String targetUid) {
    return _applyBundleMutation(
      () => ref.read(sendCheerUseCaseProvider)(targetUid),
    );
  }

  Future<bool> createDuel({
    required String opponentUid,
    required String opponentName,
  }) {
    return _applyBundleMutation(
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
      () => ref.read(respondToDuelUseCaseProvider)(
        duelId: duelId,
        accept: accept,
      ),
    );
  }

  Future<bool> sendFriendRequest(String friendCode) {
    return _applyBundleMutation(
      () => ref.read(sendFriendRequestUseCaseProvider)(friendCode),
    );
  }

  Future<String?> sendFriendRequestWithError(String friendCode) async {
    if (_isDisposed) return null;
    final result = await ref.read(sendFriendRequestUseCaseProvider)(friendCode);
    if (_isDisposed) return null;

    return result.fold(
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
  }

  Future<bool> respondToFriendRequest({
    required String requestId,
    required bool accept,
  }) {
    return _applyBundleMutation(
      () => ref.read(respondToFriendRequestUseCaseProvider)(
        requestId: requestId,
        accept: accept,
      ),
    );
  }

  Future<bool> cancelFriendRequest(String requestId) {
    return _applyBundleMutation(
      () => ref.read(cancelFriendRequestUseCaseProvider)(requestId),
    );
  }

  Future<bool> _applyBundleMutation(
    Future<Either<Failure, ProfileBundleEntity>> Function() action,
  ) async {
    if (_isDisposed) return false;
    final result = await action();
    if (_isDisposed) return false;

    return result.fold(
      (failure) {
        final latest = state.value ?? const ProfileState();
        state = AsyncData(latest.copyWith(activeFailure: failure));
        return false;
      },
      (bundle) {
        final latest = state.value ?? const ProfileState();
        state = AsyncData(
          latest.copyWith(
            bundle: bundle,
            isLoading: false,
            clearFailure: true,
          ),
        );
        return true;
      },
    );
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

final profileNotifierProvider =
    AsyncNotifierProvider<ProfileNotifier, ProfileState>(
      ProfileNotifier.new,
    );
