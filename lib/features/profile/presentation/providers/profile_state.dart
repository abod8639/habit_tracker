import 'package:habit_tracker/core/error/failures.dart';
import '../../domain/entities/leaderboard_entry_entity.dart';
import '../../domain/entities/league_tier.dart';
import '../../domain/entities/profile_bundle_entity.dart';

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
  final bool isMutating;
  final Failure? activeFailure;
  final ProfileCelebrationEvent? pendingCelebration;

  const ProfileState({
    this.bundle,
    this.selectedLeaderboardTab = 0,
    this.isLoading = false,
    this.isMutating = false,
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
    bool? isMutating,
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
      isMutating: isMutating ?? this.isMutating,
      activeFailure: clearFailure
          ? null
          : (activeFailure ?? this.activeFailure),
      pendingCelebration: clearCelebration
          ? null
          : (pendingCelebration ?? this.pendingCelebration),
    );
  }
}
