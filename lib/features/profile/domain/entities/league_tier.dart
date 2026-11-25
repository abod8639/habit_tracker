/// Competitive league tiers determined by weekly XP.
enum LeagueTier {
  bronze,
  silver,
  gold,
  platinum,
  diamond;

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
