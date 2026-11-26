import '../../domain/entities/leaderboard_entry_entity.dart';
import '../../domain/entities/league_tier.dart';
import '../../domain/entities/profile_customization.dart';

class LeaderboardEntryModel {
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

  const LeaderboardEntryModel({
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

  factory LeaderboardEntryModel.fromEntity(LeaderboardEntryEntity entity) {
    return LeaderboardEntryModel(
      uid: entity.uid,
      displayName: entity.displayName,
      photoUrl: entity.photoUrl,
      weeklyXp: entity.weeklyXp,
      totalXp: entity.totalXp,
      level: entity.level,
      currentStreak: entity.currentStreak,
      bestStreak: entity.bestStreak,
      unlockedBadgesCount: entity.unlockedBadgesCount,
      league: entity.league,
      rank: entity.rank,
      isCurrentUser: entity.isCurrentUser,
      bio: entity.bio,
      equippedTitleId: entity.equippedTitleId,
      equippedFrameId: entity.equippedFrameId,
      pinnedBadgeIds: entity.pinnedBadgeIds,
      friendCode: entity.friendCode,
      cheerCount: entity.cheerCount,
      lastWeekRank: entity.lastWeekRank,
      isPrivate: entity.isPrivate,
    );
  }

  LeaderboardEntryEntity toEntity() {
    return LeaderboardEntryEntity(
      uid: uid,
      displayName: displayName,
      photoUrl: photoUrl,
      weeklyXp: weeklyXp,
      totalXp: totalXp,
      level: level,
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      unlockedBadgesCount: unlockedBadgesCount,
      league: league,
      rank: rank,
      isCurrentUser: isCurrentUser,
      bio: bio,
      equippedTitleId: equippedTitleId,
      equippedFrameId: equippedFrameId,
      pinnedBadgeIds: pinnedBadgeIds,
      friendCode: friendCode,
      cheerCount: cheerCount,
      lastWeekRank: lastWeekRank,
      isPrivate: isPrivate,
    );
  }

  factory LeaderboardEntryModel.fromMap(
    Map<String, dynamic> map, {
    String? docId,
    String? currentUid,
    String? currentWeekKey,
    int fallbackRank = 0,
  }) {
    final uid = (map['uid'] as String?) ?? docId ?? '';
    final entryWeekKey = map['weekKey'] as String?;
    final rawWeeklyXp = (map['weeklyXp'] as num?)?.toInt() ?? 0;
    final effectiveWeeklyXp =
        (currentWeekKey != null &&
            entryWeekKey != null &&
            entryWeekKey != currentWeekKey)
        ? 0
        : rawWeeklyXp;

    final rawPinned = map['pinnedBadgeIds'] as List<dynamic>? ?? const [];
    final pinned = rawPinned
        .whereType<String>()
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .take(ProfileCustomization.maxPinnedBadges)
        .toList();

    final rawBio = (map['bio'] as String?)?.trim();
    final rawTitle = (map['equippedTitleId'] as String?)?.trim();
    final rawFrame = (map['equippedFrameId'] as String?)?.trim();
    final rawFriendCode = (map['friendCode'] as String?)?.trim();

    return LeaderboardEntryModel(
      uid: uid,
      displayName: (map['displayName'] as String?)?.trim().isNotEmpty == true
          ? (map['displayName'] as String).trim()
          : 'Habit Hero',
      photoUrl: map['photoUrl'] as String?,
      weeklyXp: effectiveWeeklyXp,
      totalXp: (map['totalXp'] as num?)?.toInt() ?? 0,
      level: ((map['level'] as num?)?.toInt() ?? 1).clamp(1, 999),
      currentStreak: (map['currentStreak'] as num?)?.toInt() ?? 0,
      bestStreak: (map['bestStreak'] as num?)?.toInt() ?? 0,
      unlockedBadgesCount:
          (map['unlockedBadgesCount'] as num?)?.toInt() ?? 0,
      league: LeagueTier.fromWeeklyXp(effectiveWeeklyXp),
      rank: (map['rank'] as num?)?.toInt() ?? fallbackRank,
      isCurrentUser: currentUid != null && uid == currentUid,
      bio: (rawBio != null && rawBio.isNotEmpty) ? rawBio : null,
      equippedTitleId:
          (rawTitle != null && rawTitle.isNotEmpty) ? rawTitle : null,
      equippedFrameId:
          (rawFrame != null && rawFrame.isNotEmpty) ? rawFrame : null,
      pinnedBadgeIds: pinned,
      friendCode: (rawFriendCode != null && rawFriendCode.isNotEmpty)
          ? rawFriendCode
          : (uid.isNotEmpty ? ProfileCustomization.friendCodeForUid(uid) : null),
      cheerCount: (map['cheerCount'] as num?)?.toInt() ?? 0,
      lastWeekRank: (map['lastWeekRank'] as num?)?.toInt(),
      isPrivate: map['isPrivate'] as bool? ?? false,
    );
  }

  LeaderboardEntryModel copyWith({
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
    return LeaderboardEntryModel(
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

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'displayName': displayName,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'weeklyXp': weeklyXp,
      'totalXp': totalXp,
      'level': level,
      'currentStreak': currentStreak,
      'bestStreak': bestStreak,
      'unlockedBadgesCount': unlockedBadgesCount,
      'league': league.name,
      'rank': rank,
      'isCurrentUser': isCurrentUser,
      if (bio != null) 'bio': bio,
      if (equippedTitleId != null) 'equippedTitleId': equippedTitleId,
      if (equippedFrameId != null) 'equippedFrameId': equippedFrameId,
      if (pinnedBadgeIds.isNotEmpty) 'pinnedBadgeIds': pinnedBadgeIds,
      if (friendCode != null) 'friendCode': friendCode,
      'cheerCount': cheerCount,
      if (lastWeekRank != null) 'lastWeekRank': lastWeekRank,
      'isPrivate': isPrivate,
    };
  }
}
