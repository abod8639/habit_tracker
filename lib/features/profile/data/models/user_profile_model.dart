import '../../domain/entities/league_tier.dart';
import '../../domain/entities/profile_bundle_entity.dart';
import '../../domain/entities/user_profile_entity.dart';
import 'badge_model.dart';
import 'leaderboard_entry_model.dart';

class UserProfileModel {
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
  final List<BadgeModel> badges;
  final List<BadgeModel> streakMilestones;
  final bool isGuest;
  final DateTime? lastSyncedAt;

  const UserProfileModel({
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

  factory UserProfileModel.fromEntity(UserProfileEntity entity) {
    return UserProfileModel(
      uid: entity.uid,
      displayName: entity.displayName,
      email: entity.email,
      photoUrl: entity.photoUrl,
      totalXp: entity.totalXp,
      weeklyXp: entity.weeklyXp,
      level: entity.level,
      xpIntoCurrentLevel: entity.xpIntoCurrentLevel,
      xpNeededForNextLevel: entity.xpNeededForNextLevel,
      currentStreak: entity.currentStreak,
      bestStreak: entity.bestStreak,
      totalHabitsCount: entity.totalHabitsCount,
      completedTodayCount: entity.completedTodayCount,
      totalActiveDays: entity.totalActiveDays,
      perfectDaysCount: entity.perfectDaysCount,
      weeklyRank: entity.weeklyRank,
      globalRank: entity.globalRank,
      league: entity.league,
      badges: entity.badges.map(BadgeModel.fromEntity).toList(),
      streakMilestones: entity.streakMilestones
          .map(BadgeModel.fromEntity)
          .toList(),
      isGuest: entity.isGuest,
      lastSyncedAt: entity.lastSyncedAt,
    );
  }

  UserProfileEntity toEntity() {
    return UserProfileEntity(
      uid: uid,
      displayName: displayName,
      email: email,
      photoUrl: photoUrl,
      totalXp: totalXp,
      weeklyXp: weeklyXp,
      level: level,
      xpIntoCurrentLevel: xpIntoCurrentLevel,
      xpNeededForNextLevel: xpNeededForNextLevel,
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      totalHabitsCount: totalHabitsCount,
      completedTodayCount: completedTodayCount,
      totalActiveDays: totalActiveDays,
      perfectDaysCount: perfectDaysCount,
      weeklyRank: weeklyRank,
      globalRank: globalRank,
      league: league,
      badges: badges.map((b) => b.toEntity()).toList(),
      streakMilestones: streakMilestones.map((m) => m.toEntity()).toList(),
      isGuest: isGuest,
      lastSyncedAt: lastSyncedAt,
    );
  }

  factory UserProfileModel.fromMap(Map<String, dynamic> map) {
    final rawBadges = map['badges'] as List<dynamic>? ?? const [];
    final rawStreaks = map['streakMilestones'] as List<dynamic>? ?? const [];
    final lastSyncedStr = map['lastSyncedAt'] as String?;

    return UserProfileModel(
      uid: map['uid'] as String? ?? 'guest',
      displayName: map['displayName'] as String? ?? 'Habit Hero',
      email: map['email'] as String?,
      photoUrl: map['photoUrl'] as String?,
      totalXp: (map['totalXp'] as num?)?.toInt() ?? 0,
      weeklyXp: (map['weeklyXp'] as num?)?.toInt() ?? 0,
      level: (map['level'] as num?)?.toInt() ?? 1,
      xpIntoCurrentLevel: (map['xpIntoCurrentLevel'] as num?)?.toInt() ?? 0,
      xpNeededForNextLevel:
          (map['xpNeededForNextLevel'] as num?)?.toInt() ?? 150,
      currentStreak: (map['currentStreak'] as num?)?.toInt() ?? 0,
      bestStreak: (map['bestStreak'] as num?)?.toInt() ?? 0,
      totalHabitsCount: (map['totalHabitsCount'] as num?)?.toInt() ?? 0,
      completedTodayCount: (map['completedTodayCount'] as num?)?.toInt() ?? 0,
      totalActiveDays: (map['totalActiveDays'] as num?)?.toInt() ?? 0,
      perfectDaysCount: (map['perfectDaysCount'] as num?)?.toInt() ?? 0,
      weeklyRank: (map['weeklyRank'] as num?)?.toInt(),
      globalRank: (map['globalRank'] as num?)?.toInt(),
      league: LeagueTier.fromName(map['league'] as String?),
      badges: rawBadges
          .whereType<Map>()
          .map((m) => BadgeModel.fromMap(Map<String, dynamic>.from(m)))
          .toList(),
      streakMilestones: rawStreaks
          .whereType<Map>()
          .map((m) => BadgeModel.fromMap(Map<String, dynamic>.from(m)))
          .toList(),
      isGuest: map['isGuest'] as bool? ?? true,
      lastSyncedAt:
          lastSyncedStr != null ? DateTime.tryParse(lastSyncedStr) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'displayName': displayName,
      if (email != null) 'email': email,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'totalXp': totalXp,
      'weeklyXp': weeklyXp,
      'level': level,
      'xpIntoCurrentLevel': xpIntoCurrentLevel,
      'xpNeededForNextLevel': xpNeededForNextLevel,
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      'totalHabitsCount': totalHabitsCount,
      'completedTodayCount': completedTodayCount,
      'totalActiveDays': totalActiveDays,
      'perfectDaysCount': perfectDaysCount,
      if (weeklyRank != null) 'weeklyRank': weeklyRank,
      if (globalRank != null) 'globalRank': globalRank,
      'league': league.name,
      'badges': badges.map((b) => b.toMap()).toList(),
      'streakMilestones': streakMilestones.map((m) => m.toMap()).toList(),
      'isGuest': isGuest,
      if (lastSyncedAt != null) 'lastSyncedAt': lastSyncedAt!.toIso8601String(),
    };
  }

  /// Sanitized public projection stored in `public_profiles/{uid}`
  /// so private habit names and email addresses are never exposed to peers.
  Map<String, dynamic> toPublicFirestoreMap({required String weekKey}) {
    return {
      'uid': uid,
      'displayName': displayName,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'totalXp': totalXp,
      'weeklyXp': weeklyXp,
      'weekKey': weekKey,
      'level': level,
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      'league': league.name,
      'unlockedBadgesCount': badges.where((b) => b.isUnlocked).length,
    };
  }
}

class ProfileBundleModel {
  final UserProfileModel profile;
  final List<LeaderboardEntryModel> weeklyLeaderboard;
  final List<LeaderboardEntryModel> allTimeLeaderboard;
  final bool isCloudSynced;

  const ProfileBundleModel({
    required this.profile,
    this.weeklyLeaderboard = const [],
    this.allTimeLeaderboard = const [],
    this.isCloudSynced = false,
  });

  factory ProfileBundleModel.fromEntity(ProfileBundleEntity entity) {
    return ProfileBundleModel(
      profile: UserProfileModel.fromEntity(entity.profile),
      weeklyLeaderboard: entity.weeklyLeaderboard
          .map(LeaderboardEntryModel.fromEntity)
          .toList(),
      allTimeLeaderboard: entity.allTimeLeaderboard
          .map(LeaderboardEntryModel.fromEntity)
          .toList(),
      isCloudSynced: entity.isCloudSynced,
    );
  }

  ProfileBundleEntity toEntity() {
    return ProfileBundleEntity(
      profile: profile.toEntity(),
      weeklyLeaderboard: weeklyLeaderboard.map((e) => e.toEntity()).toList(),
      allTimeLeaderboard: allTimeLeaderboard.map((e) => e.toEntity()).toList(),
      isCloudSynced: isCloudSynced,
    );
  }

  factory ProfileBundleModel.fromMap(Map<String, dynamic> map) {
    final weeklyRaw = map['weeklyLeaderboard'] as List<dynamic>? ?? const [];
    final allTimeRaw = map['allTimeLeaderboard'] as List<dynamic>? ?? const [];

    return ProfileBundleModel(
      profile: UserProfileModel.fromMap(
        Map<String, dynamic>.from(map['profile'] as Map? ?? const {}),
      ),
      weeklyLeaderboard: weeklyRaw
          .whereType<Map>()
          .map((m) => LeaderboardEntryModel.fromMap(Map<String, dynamic>.from(m)))
          .toList(),
      allTimeLeaderboard: allTimeRaw
          .whereType<Map>()
          .map((m) => LeaderboardEntryModel.fromMap(Map<String, dynamic>.from(m)))
          .toList(),
      isCloudSynced: map['isCloudSynced'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'profile': profile.toMap(),
      'weeklyLeaderboard': weeklyLeaderboard.map((e) => e.toMap()).toList(),
      'allTimeLeaderboard': allTimeLeaderboard.map((e) => e.toMap()).toList(),
      'isCloudSynced': isCloudSynced,
    };
  }
}
