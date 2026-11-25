import 'package:equatable/equatable.dart';
import 'badge_entity.dart';
import 'league_tier.dart';

class UserProfileEntity extends Equatable {
  final String uid;
  final String displayName;
  final String? email;
  final String? photoUrl;
  final int totalXp;
  final int weeklyXp;
  final int level;
  final int xpIntoCurrentLevel;
  final int xpNeededForNextLevel;
  final int currentStreak;
  final int bestStreak;
  final int totalHabitsCount;
  final int completedTodayCount;
  final int totalActiveDays;
  final int perfectDaysCount;
  final int? weeklyRank;
  final int? globalRank;
  final LeagueTier league;
  final List<BadgeEntity> badges;
  final List<BadgeEntity> streakMilestones;
  final bool isGuest;
  final DateTime? lastSyncedAt;

  const UserProfileEntity({
    required this.uid,
    required this.displayName,
    this.email,
    this.photoUrl,
    required this.totalXp,
    required this.weeklyXp,
    required this.level,
    required this.xpIntoCurrentLevel,
    required this.xpNeededForNextLevel,
    required this.currentStreak,
    required this.bestStreak,
    required this.totalHabitsCount,
    required this.completedTodayCount,
    required this.totalActiveDays,
    required this.perfectDaysCount,
    this.weeklyRank,
    this.globalRank,
    required this.league,
    required this.badges,
    this.streakMilestones = const [],
    required this.isGuest,
    this.lastSyncedAt,
  });

  double get levelProgress {
    if (xpNeededForNextLevel <= 0) return 0.0;
    return (xpIntoCurrentLevel / xpNeededForNextLevel).clamp(0.0, 1.0);
  }

  int get unlockedBadgesCount => badges.where((b) => b.isUnlocked).length;

  int get unlockedStreakMilestonesCount =>
      streakMilestones.where((m) => m.isUnlocked).length;

  UserProfileEntity copyWith({
    String? uid,
    String? displayName,
    String? email,
    String? photoUrl,
    int? totalXp,
    int? weeklyXp,
    int? level,
    int? xpIntoCurrentLevel,
    int? xpNeededForNextLevel,
    int? currentStreak,
    int? bestStreak,
    int? totalHabitsCount,
    int? completedTodayCount,
    int? totalActiveDays,
    int? perfectDaysCount,
    int? weeklyRank,
    int? globalRank,
    LeagueTier? league,
    List<BadgeEntity>? badges,
    List<BadgeEntity>? streakMilestones,
    bool? isGuest,
    DateTime? lastSyncedAt,
  }) {
    return UserProfileEntity(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      totalXp: totalXp ?? this.totalXp,
      weeklyXp: weeklyXp ?? this.weeklyXp,
      level: level ?? this.level,
      xpIntoCurrentLevel: xpIntoCurrentLevel ?? this.xpIntoCurrentLevel,
      xpNeededForNextLevel: xpNeededForNextLevel ?? this.xpNeededForNextLevel,
      currentStreak: currentStreak ?? this.currentStreak,
      bestStreak: bestStreak ?? this.bestStreak,
      totalHabitsCount: totalHabitsCount ?? this.totalHabitsCount,
      completedTodayCount: completedTodayCount ?? this.completedTodayCount,
      totalActiveDays: totalActiveDays ?? this.totalActiveDays,
      perfectDaysCount: perfectDaysCount ?? this.perfectDaysCount,
      weeklyRank: weeklyRank ?? this.weeklyRank,
      globalRank: globalRank ?? this.globalRank,
      league: league ?? this.league,
      badges: badges ?? this.badges,
      streakMilestones: streakMilestones ?? this.streakMilestones,
      isGuest: isGuest ?? this.isGuest,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  @override
  List<Object?> get props => [
    uid,
    displayName,
    email,
    photoUrl,
    totalXp,
    weeklyXp,
    level,
    xpIntoCurrentLevel,
    xpNeededForNextLevel,
    currentStreak,
    bestStreak,
    totalHabitsCount,
    completedTodayCount,
    totalActiveDays,
    perfectDaysCount,
    weeklyRank,
    globalRank,
    league,
    badges,
    streakMilestones,
    isGuest,
    lastSyncedAt,
  ];
}
