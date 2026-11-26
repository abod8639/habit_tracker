import 'package:equatable/equatable.dart';
import 'badge_entity.dart';
import 'league_tier.dart';
import 'weekly_quest_entity.dart';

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

  // Competitive Identity & Arena fields (Phases 2–4)
  final String? bio;
  final String? equippedTitleId;
  final String? equippedFrameId;
  final List<String> pinnedBadgeIds;
  final String? friendCode;
  final int cheerCount;
  final int? lastWeekRank;
  final int weeklyActiveDays;
  final int weeklyPerfectDays;
  final XpBreakdownEntity totalXpBreakdown;
  final XpBreakdownEntity weeklyXpBreakdown;
  final List<WeeklyQuestEntity> weeklyQuests;
  final bool isPrivate;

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
    this.bio,
    this.equippedTitleId,
    this.equippedFrameId,
    this.pinnedBadgeIds = const [],
    this.friendCode,
    this.cheerCount = 0,
    this.lastWeekRank,
    this.weeklyActiveDays = 0,
    this.weeklyPerfectDays = 0,
    this.totalXpBreakdown = const XpBreakdownEntity(),
    this.weeklyXpBreakdown = const XpBreakdownEntity(),
    this.weeklyQuests = const [],
    this.isPrivate = false,
  });

  double get levelProgress {
    if (xpNeededForNextLevel <= 0) return 0.0;
    return (xpIntoCurrentLevel / xpNeededForNextLevel).clamp(0.0, 1.0);
  }

  int get unlockedBadgesCount => badges.where((b) => b.isUnlocked).length;

  int get unlockedStreakMilestonesCount =>
      streakMilestones.where((m) => m.isUnlocked).length;

  /// All unlocked badges + unlocked streak milestones deduplicated by ID.
  List<BadgeEntity> get allUnlockedBadges {
    final map = <String, BadgeEntity>{};
    for (final b in [...badges, ...streakMilestones]) {
      if (b.isUnlocked) {
        map.putIfAbsent(b.id, () => b);
      }
    }
    return map.values.toList();
  }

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
    String? bio,
    bool clearBio = false,
    String? equippedTitleId,
    String? equippedFrameId,
    List<String>? pinnedBadgeIds,
    String? friendCode,
    int? cheerCount,
    int? lastWeekRank,
    int? weeklyActiveDays,
    int? weeklyPerfectDays,
    XpBreakdownEntity? totalXpBreakdown,
    XpBreakdownEntity? weeklyXpBreakdown,
    List<WeeklyQuestEntity>? weeklyQuests,
    bool? isPrivate,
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
      bio: clearBio ? null : (bio ?? this.bio),
      equippedTitleId: equippedTitleId ?? this.equippedTitleId,
      equippedFrameId: equippedFrameId ?? this.equippedFrameId,
      pinnedBadgeIds: pinnedBadgeIds ?? this.pinnedBadgeIds,
      friendCode: friendCode ?? this.friendCode,
      cheerCount: cheerCount ?? this.cheerCount,
      lastWeekRank: lastWeekRank ?? this.lastWeekRank,
      weeklyActiveDays: weeklyActiveDays ?? this.weeklyActiveDays,
      weeklyPerfectDays: weeklyPerfectDays ?? this.weeklyPerfectDays,
      totalXpBreakdown: totalXpBreakdown ?? this.totalXpBreakdown,
      weeklyXpBreakdown: weeklyXpBreakdown ?? this.weeklyXpBreakdown,
      weeklyQuests: weeklyQuests ?? this.weeklyQuests,
      isPrivate: isPrivate ?? this.isPrivate,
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
    bio,
    equippedTitleId,
    equippedFrameId,
    pinnedBadgeIds,
    friendCode,
    cheerCount,
    lastWeekRank,
    weeklyActiveDays,
    weeklyPerfectDays,
    totalXpBreakdown,
    weeklyXpBreakdown,
    weeklyQuests,
    isPrivate,
  ];
}
