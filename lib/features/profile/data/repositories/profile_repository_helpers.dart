import 'package:habit_tracker/features/auth/domain/entities/auth_entity.dart';
import '../../domain/entities/badge_entity.dart';
import '../../domain/entities/leaderboard_entry_entity.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../datasources/profile_local_datasource.dart';
import '../models/badge_model.dart';

/// Pure helper utilities shared across profile repository delegates.
abstract final class ProfileRepositoryHelpers {
  static bool isCustomizationEmpty(ProfileCustomizationLocalData data) {
    return data.bio == null &&
        data.equippedTitleId == null &&
        data.equippedFrameId == null &&
        data.pinnedBadgeIds.isEmpty;
  }

  static String dateKeyFor(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  static String normalizeFriendCode(String friendCode) {
    var normalized = friendCode
        .trim()
        .toUpperCase()
        .replaceAll('-', '')
        .replaceAll(' ', '');
    if (normalized.startsWith('CODE:')) {
      normalized = normalized.substring(5).trim();
    }
    if (normalized.startsWith('كود:')) {
      normalized = normalized.substring(4).trim();
    }
    if (!normalized.startsWith('HT') && normalized.length == 6) {
      normalized = 'HT$normalized';
    }
    return normalized;
  }

  static LeaderboardEntryEntity entryFromProfile(UserProfileEntity profile) {
    return LeaderboardEntryEntity(
      uid: profile.uid,
      displayName: profile.displayName,
      photoUrl: profile.photoUrl,
      weeklyXp: profile.weeklyXp,
      totalXp: profile.totalXp,
      level: profile.level,
      currentStreak: profile.currentStreak,
      bestStreak: profile.bestStreak,
      unlockedBadgesCount: profile.unlockedBadgesCount,
      league: profile.league,
      rank: profile.weeklyRank ?? 0,
      isCurrentUser: true,
      bio: profile.bio,
      equippedTitleId: profile.equippedTitleId,
      equippedFrameId: profile.equippedFrameId,
      pinnedBadgeIds: profile.pinnedBadgeIds,
      friendCode: profile.friendCode,
      cheerCount: profile.cheerCount,
      lastWeekRank: profile.lastWeekRank,
    );
  }

  static String clampName(String raw, {required String fallback}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return fallback;
    return trimmed.length > 80 ? trimmed.substring(0, 80) : trimmed;
  }

  static String resolveDisplayName(
    AuthEntity? user, {
    String? customDisplayName,
  }) {
    final custom = customDisplayName?.trim();
    if (custom != null && custom.isNotEmpty) {
      return clampName(custom, fallback: 'Habit Hero');
    }
    if (user == null) return 'Guest';
    final name = user.displayName?.trim();
    if (name != null && name.isNotEmpty) {
      return clampName(name, fallback: 'Habit Hero');
    }
    final email = user.email?.trim();
    if (email != null && email.contains('@')) {
      return clampName(email.split('@').first, fallback: 'Habit Hero');
    }
    return 'Habit Hero';
  }

  static int? findUserRank(List<LeaderboardEntryEntity> board, String uid) {
    final idx = board.indexWhere((e) => e.uid == uid);
    return idx >= 0 ? board[idx].rank : null;
  }

  static List<LeaderboardEntryEntity> withCurrentUserFallback({
    required List<LeaderboardEntryEntity> board,
    required UserProfileEntity profile,
    required bool weekly,
  }) {
    final updated = board
        .where((e) => e.uid != profile.uid)
        .map((e) => e.copyWith(isCurrentUser: false))
        .toList();

    updated.add(entryFromProfile(profile));

    updated.sort((a, b) {
      final cmp = weekly
          ? b.weeklyXp.compareTo(a.weeklyXp)
          : b.totalXp.compareTo(a.totalXp);
      if (cmp != 0) return cmp;
      return b.totalXp.compareTo(a.totalXp);
    });

    return [
      for (int i = 0; i < updated.length; i++) updated[i].copyWith(rank: i + 1),
    ];
  }

  static List<BadgeEntity> mergeSeedBadges({
    required List<BadgeEntity> localBadges,
    required Map<String, DateTime> cloudDates,
  }) {
    if (cloudDates.isEmpty) return localBadges;

    final merged = <BadgeEntity>[];
    final seenIds = <String>{};

    for (final badge in localBadges) {
      seenIds.add(badge.id);
      final cloudDate = cloudDates[badge.id];
      if (cloudDate != null) {
        final localDate = badge.unlockedAt;
        final earliest =
            (localDate != null && localDate.isBefore(cloudDate))
            ? localDate
            : cloudDate;
        merged.add(badge.copyWith(isUnlocked: true, unlockedAt: earliest));
      } else {
        merged.add(badge);
      }
    }

    for (final entry in cloudDates.entries) {
      if (seenIds.contains(entry.key)) continue;
      merged.add(
        BadgeEntity(
          id: entry.key,
          category: BadgeCategory.milestone,
          rarity: BadgeRarity.common,
          targetValue: 1,
          currentValue: 1,
          isUnlocked: true,
          unlockedAt: entry.value,
        ),
      );
    }

    return merged;
  }

  static List<BadgeModel> collectMissingCloudBadges({
    required List<BadgeEntity> badges,
    required List<BadgeEntity> milestones,
    required Map<String, DateTime> cloudDates,
  }) {
    final toUpload = <String, BadgeModel>{};
    for (final item in [...badges, ...milestones]) {
      if (!item.isUnlocked || item.unlockedAt == null) continue;
      if (cloudDates.containsKey(item.id)) continue;

      final existing = toUpload[item.id];
      if (existing == null ||
          item.unlockedAt!.isBefore(existing.unlockedAt!)) {
        toUpload[item.id] = BadgeModel.fromEntity(item);
      }
    }
    return toUpload.values.toList();
  }
}
