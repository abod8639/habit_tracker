import '../../domain/entities/league_tier.dart';
import '../../domain/entities/profile_bundle_entity.dart';
import '../../domain/entities/profile_customization.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/entities/weekly_quest_entity.dart';
import 'badge_model.dart';
import 'duel_model.dart';
import 'friend_request_model.dart';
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
      bio: entity.bio,
      equippedTitleId: entity.equippedTitleId,
      equippedFrameId: entity.equippedFrameId,
      pinnedBadgeIds: entity.pinnedBadgeIds,
      friendCode: entity.friendCode,
      cheerCount: entity.cheerCount,
      lastWeekRank: entity.lastWeekRank,
      weeklyActiveDays: entity.weeklyActiveDays,
      weeklyPerfectDays: entity.weeklyPerfectDays,
      totalXpBreakdown: entity.totalXpBreakdown,
      weeklyXpBreakdown: entity.weeklyXpBreakdown,
      weeklyQuests: entity.weeklyQuests,
      isPrivate: entity.isPrivate,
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
      bio: bio,
      equippedTitleId: equippedTitleId,
      equippedFrameId: equippedFrameId,
      pinnedBadgeIds: pinnedBadgeIds,
      friendCode: friendCode,
      cheerCount: cheerCount,
      lastWeekRank: lastWeekRank,
      weeklyActiveDays: weeklyActiveDays,
      weeklyPerfectDays: weeklyPerfectDays,
      totalXpBreakdown: totalXpBreakdown,
      weeklyXpBreakdown: weeklyXpBreakdown,
      weeklyQuests: weeklyQuests,
      isPrivate: isPrivate,
    );
  }

  factory UserProfileModel.fromMap(Map<String, dynamic> map) {
    final rawBadges = map['badges'] as List<dynamic>? ?? const [];
    final rawStreaks = map['streakMilestones'] as List<dynamic>? ?? const [];
    final rawPinned = map['pinnedBadgeIds'] as List<dynamic>? ?? const [];
    final rawQuests = map['weeklyQuests'] as List<dynamic>? ?? const [];
    final lastSyncedStr = map['lastSyncedAt'] as String?;

    XpBreakdownEntity parseBreakdown(dynamic raw) {
      if (raw is! Map) return const XpBreakdownEntity();
      final m = Map<String, dynamic>.from(raw);
      return XpBreakdownEntity(
        baseXp: (m['baseXp'] as num?)?.toInt() ?? 0,
        perfectBonusXp: (m['perfectBonusXp'] as num?)?.toInt() ?? 0,
        streakMultiplierBonusXp:
            (m['streakMultiplierBonusXp'] as num?)?.toInt() ?? 0,
        achievementBonusXp: (m['achievementBonusXp'] as num?)?.toInt() ?? 0,
        currentMultiplier:
            (m['currentMultiplier'] as num?)?.toDouble() ?? 1.0,
      );
    }

    final uid = map['uid'] as String? ?? 'guest';

    return UserProfileModel(
      uid: uid,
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
      bio: map['bio'] as String?,
      equippedTitleId: map['equippedTitleId'] as String?,
      equippedFrameId: map['equippedFrameId'] as String?,
      pinnedBadgeIds: rawPinned
          .whereType<String>()
          .take(ProfileCustomization.maxPinnedBadges)
          .toList(),
      friendCode:
          (map['friendCode'] as String?) ??
          ProfileCustomization.friendCodeForUid(uid),
      cheerCount: (map['cheerCount'] as num?)?.toInt() ?? 0,
      lastWeekRank: (map['lastWeekRank'] as num?)?.toInt(),
      weeklyActiveDays: (map['weeklyActiveDays'] as num?)?.toInt() ?? 0,
      weeklyPerfectDays: (map['weeklyPerfectDays'] as num?)?.toInt() ?? 0,
      totalXpBreakdown: parseBreakdown(map['totalXpBreakdown']),
      weeklyXpBreakdown: parseBreakdown(map['weeklyXpBreakdown']),
      weeklyQuests: rawQuests
          .whereType<Map>()
          .map((m) {
            final q = Map<String, dynamic>.from(m);
            return WeeklyQuestEntity(
              id: q['id'] as String? ?? '',
              currentValue: (q['currentValue'] as num?)?.toInt() ?? 0,
              targetValue: (q['targetValue'] as num?)?.toInt() ?? 1,
              svgPath:
                  q['svgPath'] as String? ??
                  'assets/svg/badges/badge_active_14.svg',
              rewardXp: (q['rewardXp'] as num?)?.toInt() ?? 0,
            );
          })
          .where((q) => q.id.isNotEmpty)
          .toList(),
      isPrivate: map['isPrivate'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    Map<String, dynamic> serializeBreakdown(XpBreakdownEntity b) => {
      'baseXp': b.baseXp,
      'perfectBonusXp': b.perfectBonusXp,
      'streakMultiplierBonusXp': b.streakMultiplierBonusXp,
      'achievementBonusXp': b.achievementBonusXp,
      'currentMultiplier': b.currentMultiplier,
    };

    return {
      'uid': uid,
      'displayName': displayName,
      if (email != null) 'email': email,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'totalXp': totalXp,
      'weeklyXp': weeklyXp,
      'level': level,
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
      if (bio != null) 'bio': bio,
      if (equippedTitleId != null) 'equippedTitleId': equippedTitleId,
      if (equippedFrameId != null) 'equippedFrameId': equippedFrameId,
      'pinnedBadgeIds': pinnedBadgeIds,
      if (friendCode != null) 'friendCode': friendCode,
      'cheerCount': cheerCount,
      if (lastWeekRank != null) 'lastWeekRank': lastWeekRank,
      'weeklyActiveDays': weeklyActiveDays,
      'weeklyPerfectDays': weeklyPerfectDays,
      'totalXpBreakdown': serializeBreakdown(totalXpBreakdown),
      'weeklyXpBreakdown': serializeBreakdown(weeklyXpBreakdown),
      'weeklyQuests': weeklyQuests
          .map(
            (q) => {
              'id': q.id,
              'currentValue': q.currentValue,
              'targetValue': q.targetValue,
              'svgPath': q.svgPath,
              'rewardXp': q.rewardXp,
            },
          )
          .toList(),
      'isPrivate': isPrivate,
    };
  }

  /// Sanitized public projection stored in `public_profiles/{uid}`
  /// so private habit names and email addresses are never exposed to peers.
  Map<String, dynamic> toPublicFirestoreMap({required String weekKey}) {
    final resolvedFrame = ProfileCustomization.resolveFrameForProfile(
      toEntity(),
    );
    final resolvedFriendCode =
        (friendCode != null && friendCode!.trim().isNotEmpty)
        ? friendCode!.trim().toUpperCase()
        : ProfileCustomization.friendCodeForUid(uid);

    final trimmedName = displayName.trim();
    final safeName = trimmedName.isEmpty
        ? 'Habit Hero'
        : (trimmedName.length > 80
              ? trimmedName.substring(0, 80)
              : trimmedName);
    final trimmedPhoto = photoUrl?.trim();
    final safePhoto =
        (trimmedPhoto != null &&
            trimmedPhoto.isNotEmpty &&
            trimmedPhoto.length <= 1024 &&
            (trimmedPhoto.startsWith('https://') ||
                trimmedPhoto.startsWith('http://')))
        ? trimmedPhoto
        : null;

    return {
      'uid': uid,
      'displayName': safeName,
      'photoUrl': ?safePhoto,
      'totalXp': totalXp,
      'weeklyXp': weeklyXp,
      'weekKey': weekKey,
      'level': level,
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      'league': league.name,
      'unlockedBadgesCount': badges.where((b) => b.isUnlocked).length,
      'bio': bio,
      'equippedTitleId': equippedTitleId ?? 'rookie',
      'equippedFrameId': resolvedFrame.id,
      'pinnedBadgeIds': pinnedBadgeIds
          .take(ProfileCustomization.maxPinnedBadges)
          .toList(),
      'friendCode': resolvedFriendCode,
      'cheerCount': cheerCount,
      'lastWeekRank': lastWeekRank,
      'isPrivate': isPrivate,
    };
  }
}

class ProfileBundleModel {
  final UserProfileModel profile;
  final List<LeaderboardEntryModel> weeklyLeaderboard;
  final List<LeaderboardEntryModel> allTimeLeaderboard;
  final List<LeaderboardEntryModel> leagueLeaderboard;
  final List<LeaderboardEntryModel> rivalsLeaderboard;
  final List<DuelViewModel> duels;
  final List<FriendRequestModel> friendRequests;
  final List<String> cheeredTodayUids;
  final bool isCloudSynced;

  const ProfileBundleModel({
    required this.profile,
    this.weeklyLeaderboard = const [],
    this.allTimeLeaderboard = const [],
    this.leagueLeaderboard = const [],
    this.rivalsLeaderboard = const [],
    this.duels = const [],
    this.friendRequests = const [],
    this.cheeredTodayUids = const [],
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
      leagueLeaderboard: entity.leagueLeaderboard
          .map(LeaderboardEntryModel.fromEntity)
          .toList(),
      rivalsLeaderboard: entity.rivalsLeaderboard
          .map(LeaderboardEntryModel.fromEntity)
          .toList(),
      duels: entity.duels.map(DuelViewModel.fromEntity).toList(),
      friendRequests: entity.friendRequests
          .map(FriendRequestModel.fromEntity)
          .toList(),
      cheeredTodayUids: entity.cheeredTodayUids.toList(),
      isCloudSynced: entity.isCloudSynced,
    );
  }

  ProfileBundleEntity toEntity() {
    return ProfileBundleEntity(
      profile: profile.toEntity(),
      weeklyLeaderboard: weeklyLeaderboard.map((e) => e.toEntity()).toList(),
      allTimeLeaderboard: allTimeLeaderboard.map((e) => e.toEntity()).toList(),
      leagueLeaderboard: leagueLeaderboard.map((e) => e.toEntity()).toList(),
      rivalsLeaderboard: rivalsLeaderboard.map((e) => e.toEntity()).toList(),
      duels: duels.map((d) => d.toEntity()).toList(),
      friendRequests: friendRequests.map((r) => r.toEntity()).toList(),
      cheeredTodayUids: cheeredTodayUids.toSet(),
      isCloudSynced: isCloudSynced,
    );
  }

  factory ProfileBundleModel.fromMap(Map<String, dynamic> map) {
    List<LeaderboardEntryModel> parseBoard(dynamic raw) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((m) => LeaderboardEntryModel.fromMap(Map<String, dynamic>.from(m)))
          .toList();
    }

    final duelsRaw = map['duels'] as List<dynamic>? ?? const [];
    final requestsRaw = map['friendRequests'] as List<dynamic>? ?? const [];
    final cheeredRaw = map['cheeredTodayUids'] as List<dynamic>? ?? const [];

    return ProfileBundleModel(
      profile: UserProfileModel.fromMap(
        Map<String, dynamic>.from(map['profile'] as Map? ?? const {}),
      ),
      weeklyLeaderboard: parseBoard(map['weeklyLeaderboard']),
      allTimeLeaderboard: parseBoard(map['allTimeLeaderboard']),
      leagueLeaderboard: parseBoard(map['leagueLeaderboard']),
      rivalsLeaderboard: parseBoard(map['rivalsLeaderboard']),
      duels: duelsRaw
          .whereType<Map>()
          .map((m) => DuelViewModel.fromMap(Map<String, dynamic>.from(m)))
          .toList(),
      friendRequests: requestsRaw
          .whereType<Map>()
          .map((m) => FriendRequestModel.fromMap(Map<String, dynamic>.from(m)))
          .toList(),
      cheeredTodayUids: cheeredRaw.whereType<String>().toList(),
      isCloudSynced: map['isCloudSynced'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'profile': profile.toMap(),
      'weeklyLeaderboard': weeklyLeaderboard.map((e) => e.toMap()).toList(),
      'allTimeLeaderboard': allTimeLeaderboard.map((e) => e.toMap()).toList(),
      'leagueLeaderboard': leagueLeaderboard.map((e) => e.toMap()).toList(),
      'rivalsLeaderboard': rivalsLeaderboard.map((e) => e.toMap()).toList(),
      'duels': duels.map((d) => d.toMap()).toList(),
      'friendRequests': friendRequests.map((r) => r.toMap()).toList(),
      'cheeredTodayUids': cheeredTodayUids,
      'isCloudSynced': isCloudSynced,
    };
  }
}
