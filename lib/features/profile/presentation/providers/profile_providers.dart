import 'dart:async';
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
import '../../domain/entities/profile_bundle_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/usecases/get_leaderboard_usecase.dart';
import '../../domain/usecases/get_profile_bundle_usecase.dart';
import '../../domain/usecases/update_display_name_usecase.dart';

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

class ProfileCelebrationEvent {
  final int xpGained;
  final int totalXp;
  final int currentLevel;
  final int? newLevel;
  final String? unlockedBadgeId;
  final DateTime timestamp;

  const ProfileCelebrationEvent({
    this.xpGained = 0,
    this.totalXp = 0,
    this.currentLevel = 1,
    this.newLevel,
    this.unlockedBadgeId,
    required this.timestamp,
  });
}

class ProfileState {
  final ProfileBundleEntity? bundle;
  final int selectedLeaderboardTab; // 0 = Weekly, 1 = All-Time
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

  List<LeaderboardEntryEntity> get activeLeaderboard {
    final currentBundle = bundle;
    if (currentBundle == null) return const [];
    return selectedLeaderboardTab == 0
        ? currentBundle.weeklyLeaderboard
        : currentBundle.allTimeLeaderboard;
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

  Future<bool> updateDisplayName(String displayName) async {
    if (_isDisposed) return false;
    final useCase = ref.read(updateDisplayNameUseCaseProvider);
    final result = await useCase(displayName);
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

    if (xpDelta <= 0 && newLevel == null && badgeId == null) return null;
    return ProfileCelebrationEvent(
      xpGained: xpDelta > 0 ? xpDelta : 0,
      totalXp: next.profile.totalXp,
      currentLevel: next.profile.level,
      newLevel: newLevel,
      unlockedBadgeId: badgeId,
      timestamp: DateTime.now(),
    );
  }
}

final profileNotifierProvider =
    AsyncNotifierProvider<ProfileNotifier, ProfileState>(
      ProfileNotifier.new,
    );
