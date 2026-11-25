import 'dart:math' as math;

/// Pure domain helper for progressive level and XP calculations.
abstract final class ProfileLevelUtils {
  static const int baseLevelXp = 150;
  static const int levelXpIncrement = 50;

  /// Calculates `(level, xpIntoLevel, xpForNext)` from [totalXp].
  static ({int level, int xpIntoLevel, int xpForNext}) calculateLevel(
    int totalXp,
  ) {
    int remaining = math.max(0, totalXp);
    int level = 1;
    while (true) {
      final cost = baseLevelXp + (level - 1) * levelXpIncrement;
      if (remaining < cost) {
        return (level: level, xpIntoLevel: remaining, xpForNext: cost);
      }
      remaining -= cost;
      level++;
    }
  }
}
