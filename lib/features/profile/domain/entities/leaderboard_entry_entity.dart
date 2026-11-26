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
  final String? bio;
  final String? equippedTitleId;
  final String? equippedFrameId;
  final List<String> pinnedBadgeIds;
  final String? friendCode;
  final int cheerCount;
  final int? lastWeekRank;
  final bool isPrivate;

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
    this.bio,
    this.equippedTitleId,
    this.equippedFrameId,
    this.pinnedBadgeIds = const [],
    this.friendCode,
    this.cheerCount = 0,
    this.lastWeekRank,
    this.isPrivate = false,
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
    String? bio,
    String? equippedTitleId,
    String? equippedFrameId,
    List<String>? pinnedBadgeIds,
    String? friendCode,
    int? cheerCount,
    int? lastWeekRank,
    bool? isPrivate,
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
      bio: bio ?? this.bio,
      equippedTitleId: equippedTitleId ?? this.equippedTitleId,
      equippedFrameId: equippedFrameId ?? this.equippedFrameId,
      pinnedBadgeIds: pinnedBadgeIds ?? this.pinnedBadgeIds,
      friendCode: friendCode ?? this.friendCode,
      cheerCount: cheerCount ?? this.cheerCount,
      lastWeekRank: lastWeekRank ?? this.lastWeekRank,
      isPrivate: isPrivate ?? this.isPrivate,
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
    bio,
    equippedTitleId,
    equippedFrameId,
    pinnedBadgeIds,
    friendCode,
    cheerCount,
    lastWeekRank,
    isPrivate,
  ];
}
