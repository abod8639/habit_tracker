import 'dart:math' as math;
import 'package:habit_tracker/features/home/domain/entities/habit_entity.dart';
import '../../domain/entities/badge_entity.dart';
import '../../domain/entities/league_tier.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../../domain/utils/profile_level_utils.dart';

/// Deterministic, anti-cheat XP, Level, Streak, and Badge calculation engine.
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
    int weeklyXp = 0;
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
      final int baseDayXp = rawBaseXp + (isPerfect ? perfectDayBonusXp : 0);
      final int multiplierSteps = math.min(runningStreak ~/ 7, 5);
      final double multiplier = 1.0 + (multiplierSteps * 0.1);
      final int dayXp = (baseDayXp * multiplier).round();

      totalXp += dayXp;
      if (!day.isBefore(weekStart) && !day.isAfter(today)) {
        weeklyXp += dayXp;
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

    final levelData = calculateLevel(totalXp);
    final league = LeagueTier.fromWeeklyXp(weeklyXp);
    final int totalActiveDays = sortedDays.length;

    final badges = _evaluateBadges(
      totalActiveDays: totalActiveDays,
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      perfectDaysCount: perfectDaysCount,
      totalXp: totalXp,
      weeklyXp: weeklyXp,
      previousBadges: previousBadges,
      now: effectiveNow,
    );

    final streakMilestones = _evaluateStreakMilestones(
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      previousMilestones: previousStreakMilestones,
      now: effectiveNow,
    );

    return UserProfileEntity(
      uid: uid,
      displayName: displayName,
      email: email,
      photoUrl: photoUrl,
      totalXp: totalXp,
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
    );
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
        id: 'active_14',
        category: BadgeCategory.milestone,
        rarity: BadgeRarity.rare,
        target: 14,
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
        id: 'xp_master',
        category: BadgeCategory.competition,
        rarity: BadgeRarity.legendary,
        target: 2000,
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
