import 'dart:math' as math;
import 'package:habit_tracker/features/home/domain/entities/habit_entity.dart';
import '../../domain/entities/badge_entity.dart';
import '../../domain/entities/league_tier.dart';
import '../../domain/entities/profile_customization.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/entities/weekly_quest_entity.dart';
import '../../domain/utils/profile_level_utils.dart';

/// Deterministic, anti-cheat XP, Level, Streak, Badge, and Weekly Quest calculation engine.
///
/// Scoring rules:
/// - Daily base XP is capped by completion rate strength (0..10 -> 0..80 XP),
///   preventing users from farming infinite points with dummy habits.
/// - A 100% completion day (strength == 10) earns a +25 XP Perfect Day bonus.
/// - Consecutive streak days grant a multiplier from 1.0x up to 1.5x (+0.1x per 7 streak days).
abstract final class ProfileScoreCalculator {
  static const int xpPerStrengthPoint = 8;
  static const int perfectDayBonusXp = 25;
  static const int baseLevelXp = 150;
  static const int levelXpIncrement = 50;

  /// Returns an ISO-like Monday-anchored week identifier such as `2026-W48`.
  static String weekKeyFor(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    final monday = normalized.subtract(Duration(days: normalized.weekday - 1));
    final firstMondayOfYear = _firstMondayOfYear(monday.year);
    final weekNumber =
        ((monday.difference(firstMondayOfYear).inDays) ~/ 7) + 1;
    return '${monday.year}-W${weekNumber.toString().padLeft(2, '0')}';
  }

  /// Returns remaining duration from [now] until next Monday 00:00:00 local time.
  static Duration timeRemainingInWeek(DateTime now) {
    final todayStart = DateTime(now.year, now.month, now.day);
    final currentWeekMonday = todayStart.subtract(
      Duration(days: todayStart.weekday - 1),
    );
    final nextMonday = DateTime(
      currentWeekMonday.year,
      currentWeekMonday.month,
      currentWeekMonday.day + 7,
    );
    final diff = nextMonday.difference(now);
    return diff.isNegative ? Duration.zero : diff;
  }

  static DateTime _firstMondayOfYear(int year) {
    final jan4 = DateTime(year, 1, 4);
    return jan4.subtract(Duration(days: jan4.weekday - 1));
  }

  /// Calculates level progression from [totalXp].
  /// Returns `(level, xpIntoLevel, xpForNext)`.
  static ({int level, int xpIntoLevel, int xpForNext}) calculateLevel(
    int totalXp,
  ) {
    return ProfileLevelUtils.calculateLevel(totalXp);
  }

  /// Computes a full [UserProfileEntity] from live habits, heatmap data, and cached badges.
  static UserProfileEntity calculate({
    required String uid,
    required String displayName,
    String? email,
    String? photoUrl,
    required bool isGuest,
    required List<HabitEntity> habits,
    required Map<DateTime, int> heatmapData,
    List<BadgeEntity> previousBadges = const [],
    List<BadgeEntity> previousStreakMilestones = const [],
    DateTime? now,
    DateTime? lastSyncedAt,
    String? bio,
    String? equippedTitleId,
    String? equippedFrameId,
    List<String> pinnedBadgeIds = const [],
    String? friendCode,
    int cheerCount = 0,
    int? lastWeekRank,
    bool isPrivate = false,
  }) {
    final effectiveNow = now ?? DateTime.now();
    final today = DateTime(
      effectiveNow.year,
      effectiveNow.month,
      effectiveNow.day,
    );
    final weekStart = today.subtract(Duration(days: today.weekday - 1));

    // Normalize all heatmap dates and inject live today's strength
    final Map<DateTime, int> normalizedMap = {};
    heatmapData.forEach((date, strength) {
      if (strength > 0) {
        final key = DateTime(date.year, date.month, date.day);
        final clamped = strength.clamp(0, 10);
        final existing = normalizedMap[key] ?? 0;
        if (clamped > existing) {
          normalizedMap[key] = clamped;
        }
      }
    });

    final int totalHabitsCount = habits.length;
    final int completedTodayCount = habits.where((h) => h.isCompleted).length;
    final bool hasLiveTodayHabits = totalHabitsCount > 0;
    if (hasLiveTodayHabits && completedTodayCount > 0) {
      int todayStrength = ((completedTodayCount / totalHabitsCount) * 10).toInt();
      if (todayStrength == 0) todayStrength = 1;
      normalizedMap[today] = todayStrength.clamp(1, 10);
    } else if (hasLiveTodayHabits && completedTodayCount == 0) {
      normalizedMap.remove(today);
    }

    // Sort active days chronologically to compute streaks & streak-multiplied XP
    final sortedDays = normalizedMap.keys.toList()..sort();

    int totalXp = 0;
    int totalBaseXp = 0;
    int totalPerfectBonusXp = 0;
    int totalMultiplierBonusXp = 0;

    int weeklyXp = 0;
    int weeklyBaseXp = 0;
    int weeklyPerfectBonusXp = 0;
    int weeklyMultiplierBonusXp = 0;
    int weeklyActiveDays = 0;
    int weeklyPerfectDays = 0;

    int perfectDaysCount = 0;
    int bestStreak = 0;
    int runningStreak = 0;
    DateTime? prevDay;

    for (final day in sortedDays) {
      final strength = normalizedMap[day] ?? 0;
      if (strength <= 0) continue;

      if (prevDay != null && day.difference(prevDay).inDays == 1) {
        runningStreak++;
      } else {
        runningStreak = 1;
      }
      if (runningStreak > bestStreak) {
        bestStreak = runningStreak;
      }
      prevDay = day;

      final bool isToday = day == today && hasLiveTodayHabits;
      final bool isPerfect = isToday
          ? completedTodayCount == totalHabitsCount
          : strength >= 10;
      if (isPerfect) {
        perfectDaysCount++;
      }

      // Compute smooth proportional XP for today's live habits (capped at daily max)
      final int rawBaseXp = isToday
          ? ((completedTodayCount / totalHabitsCount) *
                    10 *
                    xpPerStrengthPoint)
                .round()
                .clamp(1, 10 * xpPerStrengthPoint)
          : strength * xpPerStrengthPoint;
      final int perfectBonus = isPerfect ? perfectDayBonusXp : 0;
      final int baseDayXp = rawBaseXp + perfectBonus;
      final int multiplierSteps = math.min(runningStreak ~/ 7, 5);
      final double multiplier = 1.0 + (multiplierSteps * 0.1);
      final int dayXp = (baseDayXp * multiplier).round();
      final int multiplierBonus = dayXp - baseDayXp;

      totalXp += dayXp;
      totalBaseXp += rawBaseXp;
      totalPerfectBonusXp += perfectBonus;
      totalMultiplierBonusXp += multiplierBonus;

      if (!day.isBefore(weekStart) && !day.isAfter(today)) {
        weeklyXp += dayXp;
        weeklyBaseXp += rawBaseXp;
        weeklyPerfectBonusXp += perfectBonus;
        weeklyMultiplierBonusXp += multiplierBonus;
        weeklyActiveDays++;
        if (isPerfect) {
          weeklyPerfectDays++;
        }
      }
    }

    // Current streak anchored at today or yesterday
    int currentStreak = 0;
    if (normalizedMap.containsKey(today)) {
      currentStreak = _countStreakEndingAt(normalizedMap, today);
    } else {
      final yesterday = today.subtract(const Duration(days: 1));
      if (normalizedMap.containsKey(yesterday)) {
        currentStreak = _countStreakEndingAt(normalizedMap, yesterday);
      }
    }

    final double activeMultiplier =
        1.0 + (math.min(currentStreak ~/ 7, 5) * 0.1);
    final league = LeagueTier.fromWeeklyXp(weeklyXp);
    final int totalActiveDays = sortedDays.length;

    // Deterministic fixed-point evaluation for badges + achievement bonus XP
    // so XP-threshold badges accurately reflect bonus XP from earned badges.
    int effectiveTotalXp = totalXp;
    int achievementBonusXp = 0;
    List<BadgeEntity> badges = const [];
    for (int pass = 0; pass < 3; pass++) {
      badges = _evaluateBadges(
        totalActiveDays: totalActiveDays,
        currentStreak: currentStreak,
        bestStreak: bestStreak,
        perfectDaysCount: perfectDaysCount,
        totalXp: effectiveTotalXp,
        weeklyXp: weeklyXp,
        cheerCount: math.max(0, cheerCount),
        previousBadges: previousBadges,
        now: effectiveNow,
      );
      final nextBonus = badges
          .where((b) => b.isUnlocked)
          .fold<int>(0, (sum, b) => sum + badgeRewardXp(b.rarity));
      if (nextBonus == achievementBonusXp && pass > 0) break;
      achievementBonusXp = nextBonus;
      effectiveTotalXp = totalXp + achievementBonusXp;
    }

    final levelData = calculateLevel(effectiveTotalXp);

    final streakMilestones = _evaluateStreakMilestones(
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      previousMilestones: previousStreakMilestones,
      now: effectiveNow,
    );

    final weeklyQuests = _evaluateWeeklyQuests(
      weeklyActiveDays: weeklyActiveDays,
      weeklyPerfectDays: weeklyPerfectDays,
      currentStreak: currentStreak,
      weeklyXp: weeklyXp,
    );

    final unlockedIds = <String>{
      for (final b in [...badges, ...streakMilestones])
        if (b.isUnlocked) b.id,
    };
    final validPinned = <String>[];
    for (final id in pinnedBadgeIds) {
      if (unlockedIds.contains(id) && !validPinned.contains(id)) {
        validPinned.add(id);
        if (validPinned.length >= ProfileCustomization.maxPinnedBadges) break;
      }
    }

    final String? cleanBio = bio?.trim().isNotEmpty == true
        ? bio!.trim().substring(
            0,
            math.min(bio.trim().length, ProfileCustomization.maxBioLength),
          )
        : null;

    final String resolvedFriendCode =
        (friendCode != null && friendCode.trim().isNotEmpty)
        ? friendCode.trim().toUpperCase()
        : ProfileCustomization.friendCodeForUid(uid);

    final baseProfile = UserProfileEntity(
      uid: uid,
      displayName: displayName,
      email: email,
      photoUrl: photoUrl,
      totalXp: effectiveTotalXp,
      weeklyXp: weeklyXp,
      level: levelData.level,
      xpIntoCurrentLevel: levelData.xpIntoLevel,
      xpNeededForNextLevel: levelData.xpForNext,
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      totalHabitsCount: totalHabitsCount,
      completedTodayCount: completedTodayCount,
      totalActiveDays: totalActiveDays,
      perfectDaysCount: perfectDaysCount,
      league: league,
      badges: badges,
      streakMilestones: streakMilestones,
      isGuest: isGuest,
      lastSyncedAt: lastSyncedAt,
      bio: cleanBio,
      equippedTitleId: equippedTitleId,
      equippedFrameId: equippedFrameId,
      pinnedBadgeIds: validPinned,
      friendCode: resolvedFriendCode,
      cheerCount: math.max(0, cheerCount),
      lastWeekRank: lastWeekRank,
      weeklyActiveDays: weeklyActiveDays,
      weeklyPerfectDays: weeklyPerfectDays,
      totalXpBreakdown: XpBreakdownEntity(
        baseXp: totalBaseXp,
        perfectBonusXp: totalPerfectBonusXp,
        streakMultiplierBonusXp: totalMultiplierBonusXp,
        achievementBonusXp: achievementBonusXp,
        currentMultiplier: activeMultiplier,
      ),
      weeklyXpBreakdown: XpBreakdownEntity(
        baseXp: weeklyBaseXp,
        perfectBonusXp: weeklyPerfectBonusXp,
        streakMultiplierBonusXp: weeklyMultiplierBonusXp,
        currentMultiplier: activeMultiplier,
      ),
      weeklyQuests: weeklyQuests,
      isPrivate: isPrivate,
    );

    final String resolvedTitle =
        (equippedTitleId != null &&
            ProfileCustomization.isTitleUnlocked(equippedTitleId, baseProfile))
        ? equippedTitleId
        : 'rookie';

    final String? resolvedFrame =
        (equippedFrameId != null &&
            ProfileCustomization.isFrameUnlockedForProfile(
              equippedFrameId,
              baseProfile,
            ))
        ? equippedFrameId
        : null;

    return baseProfile.copyWith(
      equippedTitleId: resolvedTitle,
      equippedFrameId: resolvedFrame,
    );
  }

  /// Deterministic bonus XP granted to `totalXp` when unlocking a badge.
  static int badgeRewardXp(BadgeRarity rarity) {
    switch (rarity) {
      case BadgeRarity.common:
        return 25;
      case BadgeRarity.rare:
        return 60;
      case BadgeRarity.epic:
        return 120;
      case BadgeRarity.legendary:
        return 250;
    }
  }

  static List<WeeklyQuestEntity> _evaluateWeeklyQuests({
    required int weeklyActiveDays,
    required int weeklyPerfectDays,
    required int currentStreak,
    required int weeklyXp,
  }) {
    return [
      WeeklyQuestEntity(
        id: 'weekly_active_5',
        currentValue: weeklyActiveDays.clamp(0, 5),
        targetValue: 5,
        svgPath: 'assets/svg/badges/badge_active_14.svg',
        rewardXp: 50,
      ),
      WeeklyQuestEntity(
        id: 'weekly_perfect_2',
        currentValue: weeklyPerfectDays.clamp(0, 2),
        targetValue: 2,
        svgPath: 'assets/svg/badges/badge_perfect_day.svg',
        rewardXp: 60,
      ),
      WeeklyQuestEntity(
        id: 'weekly_perfect_4',
        currentValue: weeklyPerfectDays.clamp(0, 4),
        targetValue: 4,
        svgPath: 'assets/svg/badges/badge_perfect_14.svg',
        rewardXp: 100,
      ),
      WeeklyQuestEntity(
        id: 'weekly_flame_7',
        currentValue: currentStreak.clamp(0, 7),
        targetValue: 7,
        svgPath: 'assets/svg/badges/streak_flame.svg',
        rewardXp: 75,
      ),
      WeeklyQuestEntity(
        id: 'weekly_xp_350',
        currentValue: weeklyXp.clamp(0, 350),
        targetValue: 350,
        svgPath: 'assets/svg/badges/badge_weekly_champ.svg',
        rewardXp: 80,
      ),
      WeeklyQuestEntity(
        id: 'weekly_xp_600',
        currentValue: weeklyXp.clamp(0, 600),
        targetValue: 600,
        svgPath: 'assets/svg/badges/badge_platinum_league.svg',
        rewardXp: 150,
      ),
    ];
  }

  static int _countStreakEndingAt(Map<DateTime, int> activeMap, DateTime end) {
    int count = 0;
    DateTime cursor = end;
    while ((activeMap[cursor] ?? 0) > 0) {
      count++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return count;
  }

  static List<BadgeEntity> _evaluateBadges({
    required int totalActiveDays,
    required int currentStreak,
    required int bestStreak,
    required int perfectDaysCount,
    required int totalXp,
    required int weeklyXp,
    required int cheerCount,
    required List<BadgeEntity> previousBadges,
    required DateTime now,
  }) {
    final prevMap = {for (final b in previousBadges) b.id: b};

    BadgeEntity buildBadge({
      required String id,
      required BadgeCategory category,
      required BadgeRarity rarity,
      required int target,
      required int current,
    }) {
      final prev = prevMap[id];
      final unlockedNow = current >= target;
      final wasUnlocked = prev?.isUnlocked ?? false;
      final effectiveUnlocked = unlockedNow || wasUnlocked;
      final effectiveCurrent = math.max(
        current,
        effectiveUnlocked ? target : 0,
      );

      return BadgeEntity(
        id: id,
        category: category,
        rarity: rarity,
        targetValue: target,
        currentValue: effectiveCurrent.clamp(0, target),
        isUnlocked: effectiveUnlocked,
        unlockedAt: effectiveUnlocked ? (prev?.unlockedAt ?? now) : null,
      );
    }

    final effectiveStreakMetric = math.max(currentStreak, bestStreak);

    return [
      buildBadge(
        id: 'first_step',
        category: BadgeCategory.milestone,
        rarity: BadgeRarity.common,
        target: 1,
        current: totalActiveDays,
      ),
      buildBadge(
        id: 'streak_3',
        category: BadgeCategory.streak,
        rarity: BadgeRarity.common,
        target: 3,
        current: effectiveStreakMetric,
      ),
      buildBadge(
        id: 'streak_7',
        category: BadgeCategory.streak,
        rarity: BadgeRarity.rare,
        target: 7,
        current: effectiveStreakMetric,
      ),
      buildBadge(
        id: 'streak_30',
        category: BadgeCategory.streak,
        rarity: BadgeRarity.epic,
        target: 30,
        current: effectiveStreakMetric,
      ),
      buildBadge(
        id: 'streak_100',
        category: BadgeCategory.streak,
        rarity: BadgeRarity.legendary,
        target: 100,
        current: effectiveStreakMetric,
      ),
      buildBadge(
        id: 'perfect_day',
        category: BadgeCategory.consistency,
        rarity: BadgeRarity.common,
        target: 1,
        current: perfectDaysCount,
      ),
      buildBadge(
        id: 'perfect_week',
        category: BadgeCategory.consistency,
        rarity: BadgeRarity.epic,
        target: 7,
        current: perfectDaysCount,
      ),
      buildBadge(
        id: 'perfect_14',
        category: BadgeCategory.consistency,
        rarity: BadgeRarity.epic,
        target: 14,
        current: perfectDaysCount,
      ),
      buildBadge(
        id: 'perfect_30',
        category: BadgeCategory.consistency,
        rarity: BadgeRarity.legendary,
        target: 30,
        current: perfectDaysCount,
      ),
      buildBadge(
        id: 'active_14',
        category: BadgeCategory.milestone,
        rarity: BadgeRarity.rare,
        target: 14,
        current: totalActiveDays,
      ),
      buildBadge(
        id: 'active_30',
        category: BadgeCategory.milestone,
        rarity: BadgeRarity.rare,
        target: 30,
        current: totalActiveDays,
      ),
      buildBadge(
        id: 'active_100',
        category: BadgeCategory.milestone,
        rarity: BadgeRarity.epic,
        target: 100,
        current: totalActiveDays,
      ),
      buildBadge(
        id: 'weekly_champ',
        category: BadgeCategory.competition,
        rarity: BadgeRarity.rare,
        target: 350,
        current: weeklyXp,
      ),
      buildBadge(
        id: 'platinum_tier',
        category: BadgeCategory.competition,
        rarity: BadgeRarity.epic,
        target: 600,
        current: weeklyXp,
      ),
      buildBadge(
        id: 'diamond_tier',
        category: BadgeCategory.competition,
        rarity: BadgeRarity.legendary,
        target: 1000,
        current: weeklyXp,
      ),
      buildBadge(
        id: 'social_beacon',
        category: BadgeCategory.competition,
        rarity: BadgeRarity.rare,
        target: 5,
        current: cheerCount,
      ),
      buildBadge(
        id: 'xp_master',
        category: BadgeCategory.competition,
        rarity: BadgeRarity.legendary,
        target: 2000,
        current: totalXp,
      ),
      buildBadge(
        id: 'xp_titan',
        category: BadgeCategory.competition,
        rarity: BadgeRarity.epic,
        target: 5000,
        current: totalXp,
      ),
      buildBadge(
        id: 'xp_immortal',
        category: BadgeCategory.competition,
        rarity: BadgeRarity.legendary,
        target: 10000,
        current: totalXp,
      ),
    ];
  }

  static List<BadgeEntity> _evaluateStreakMilestones({
    required int currentStreak,
    required int bestStreak,
    required List<BadgeEntity> previousMilestones,
    required DateTime now,
  }) {
    final prevMap = {for (final m in previousMilestones) m.id: m};
    final int metric = math.max(currentStreak, bestStreak);

    const specs = [
      (id: 'streak_3', target: 3, rarity: BadgeRarity.common),
      (id: 'streak_5', target: 5, rarity: BadgeRarity.common),
      (id: 'streak_7', target: 7, rarity: BadgeRarity.rare),
      (id: 'streak_14', target: 14, rarity: BadgeRarity.rare),
      (id: 'streak_30', target: 30, rarity: BadgeRarity.epic),
      (id: 'streak_50', target: 50, rarity: BadgeRarity.epic),
      (id: 'streak_100', target: 100, rarity: BadgeRarity.legendary),
      (id: 'streak_365', target: 365, rarity: BadgeRarity.legendary),
    ];

    return specs.map((spec) {
      final prev = prevMap[spec.id];
      final unlockedNow = metric >= spec.target;
      final wasUnlocked = prev?.isUnlocked ?? false;
      final isUnlocked = unlockedNow || wasUnlocked;
      final currentVal = isUnlocked ? spec.target : metric.clamp(0, spec.target);

      return BadgeEntity(
        id: spec.id,
        category: BadgeCategory.streak,
        rarity: spec.rarity,
        targetValue: spec.target,
        currentValue: currentVal,
        isUnlocked: isUnlocked,
        unlockedAt: isUnlocked ? (prev?.unlockedAt ?? now) : null,
      );
    }).toList();
  }
}
