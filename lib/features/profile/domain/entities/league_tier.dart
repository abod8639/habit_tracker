/// Competitive league tiers determined by weekly XP.
enum LeagueTier {
  bronze(minWeeklyXp: 0),
  silver(minWeeklyXp: 150),
  gold(minWeeklyXp: 350),
  platinum(minWeeklyXp: 600),
  diamond(minWeeklyXp: 1000);

  final int minWeeklyXp;

  const LeagueTier({required this.minWeeklyXp});

  LeagueTier? get nextTier {
    final nextIndex = index + 1;
    if (nextIndex >= LeagueTier.values.length) return null;
    return LeagueTier.values[nextIndex];
  }

  int? get nextTierXpThreshold => nextTier?.minWeeklyXp;

  int xpRemainingForNextTier(int weeklyXp) {
    final next = nextTier;
    if (next == null) return 0;
    final remaining = next.minWeeklyXp - weeklyXp;
    return remaining > 0 ? remaining : 0;
  }

  double progressInTier(int weeklyXp) {
    final next = nextTier;
    if (next == null) return 1.0;
    final span = next.minWeeklyXp - minWeeklyXp;
    if (span <= 0) return 1.0;
    return ((weeklyXp - minWeeklyXp) / span).clamp(0.0, 1.0);
  }

  static LeagueTier fromWeeklyXp(int weeklyXp) {
    if (weeklyXp >= 1000) return LeagueTier.diamond;
    if (weeklyXp >= 600) return LeagueTier.platinum;
    if (weeklyXp >= 350) return LeagueTier.gold;
    if (weeklyXp >= 150) return LeagueTier.silver;
    return LeagueTier.bronze;
  }

  static LeagueTier fromName(String? name) {
    for (final tier in LeagueTier.values) {
      if (tier.name == name) return tier;
    }
    return LeagueTier.bronze;
  }
}
