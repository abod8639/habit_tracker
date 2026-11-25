import 'package:equatable/equatable.dart';
import '../utils/profile_level_utils.dart';
import 'league_tier.dart';

class LeaderboardEntryEntity extends Equatable {
  final String uid;
  final String displayName;
  final String? photoUrl;
  final int weeklyXp;
  final int totalXp;
  final int level;
  final int currentStreak;
  final int bestStreak;
  final int unlockedBadgesCount;
  final LeagueTier league;
  final int rank;
  final bool isCurrentUser;

  const LeaderboardEntryEntity({
    required this.uid,
    required this.displayName,
    this.photoUrl,
    required this.weeklyXp,
    required this.totalXp,
    required this.level,
    required this.currentStreak,
    this.bestStreak = 0,
    this.unlockedBadgesCount = 0,
    required this.league,
    required this.rank,
    this.isCurrentUser = false,
  });

  ({int level, int xpIntoLevel, int xpForNext}) get levelBreakdown =>
      ProfileLevelUtils.calculateLevel(totalXp);

  double get levelProgress {
    final data = levelBreakdown;
    if (data.xpForNext <= 0) return 0.0;
    return (data.xpIntoLevel / data.xpForNext).clamp(0.0, 1.0);
  }

  LeaderboardEntryEntity copyWith({
    String? uid,
    String? displayName,
    String? photoUrl,
    int? weeklyXp,
    int? totalXp,
    int? level,
    int? currentStreak,
    int? bestStreak,
    int? unlockedBadgesCount,
    LeagueTier? league,
    int? rank,
    bool? isCurrentUser,
  }) {
    return LeaderboardEntryEntity(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      weeklyXp: weeklyXp ?? this.weeklyXp,
      totalXp: totalXp ?? this.totalXp,
      level: level ?? this.level,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      unlockedBadgesCount: unlockedBadgesCount ?? this.unlockedBadgesCount,
      league: league ?? this.league,
      rank: rank ?? this.rank,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
    );
  }

  @override
  List<Object?> get props => [
    uid,
    displayName,
    photoUrl,
    weeklyXp,
    totalXp,
    level,
    currentStreak,
    bestStreak,
    unlockedBadgesCount,
    league,
    rank,
    isCurrentUser,
  ];
}
