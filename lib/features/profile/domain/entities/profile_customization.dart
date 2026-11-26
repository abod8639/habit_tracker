import 'package:material_ui/material_ui.dart';
import 'badge_entity.dart';
import 'league_tier.dart';
import 'user_profile_entity.dart';

class ProfileTitleSpec {
  final String id;
  final String svgPath;
  final Color color;

  const ProfileTitleSpec({
    required this.id,
    required this.svgPath,
    required this.color,
  });
}

enum FrameUnlockSource {
  level,
  badge,
  weeklyQuests,
}

class AvatarFrameSpec {
  final String id;
  final int requiredLevel;
  final FrameUnlockSource unlockSource;
  final String? requiredBadgeId;
  final int requiredQuestsCount;
  final BadgeRarity rarity;
  final int tierOrder;
  final List<Color> gradientColors;
  final Color glowColor;
  final String svgPath;

  const AvatarFrameSpec({
    required this.id,
    this.requiredLevel = 1,
    this.unlockSource = FrameUnlockSource.level,
    this.requiredBadgeId,
    this.requiredQuestsCount = 0,
    this.rarity = BadgeRarity.common,
    this.tierOrder = 10,
    required this.gradientColors,
    required this.glowColor,
    required this.svgPath,
  });

  bool get isAchievementFrame => unlockSource != FrameUnlockSource.level;
}

/// Domain catalog & deterministic unlock rules for competitive profile titles,
/// level & achievement-unlocked avatar frames, pinned showcase badges, and
/// deterministic friend codes.
abstract final class ProfileCustomization {
  static const int maxPinnedBadges = 3;
  static const int maxBioLength = 80;

  static const List<ProfileTitleSpec> titles = [
    ProfileTitleSpec(
      id: 'rookie',
      svgPath: 'assets/svg/badges/badge_first_step.svg',
      color: Color(0xFF10B981),
    ),
    ProfileTitleSpec(
      id: 'habit_builder',
      svgPath: 'assets/svg/badges/badge_active_14.svg',
      color: Color(0xFF3B82F6),
    ),
    ProfileTitleSpec(
      id: 'streak_warrior',
      svgPath: 'assets/svg/badges/badge_streak_7.svg',
      color: Color(0xFFFF6D00),
    ),
    ProfileTitleSpec(
      id: 'perfectionist',
      svgPath: 'assets/svg/badges/badge_perfect_week.svg',
      color: Color(0xFF06B6D4),
    ),
    ProfileTitleSpec(
      id: 'weekly_titan',
      svgPath: 'assets/svg/badges/badge_weekly_champ.svg',
      color: Color(0xFFF59E0B),
    ),
    ProfileTitleSpec(
      id: 'social_beacon',
      svgPath: 'assets/svg/badges/badge_social_beacon.svg',
      color: Color(0xFFFB923C),
    ),
    ProfileTitleSpec(
      id: 'diamond_elite',
      svgPath: 'assets/svg/badges/league_diamond.svg',
      color: Color(0xFF8B5CF6),
    ),
    ProfileTitleSpec(
      id: 'century_legend',
      svgPath: 'assets/svg/badges/badge_xp_master.svg',
      color: Color(0xFFEC4899),
    ),
    ProfileTitleSpec(
      id: 'active_centurion',
      svgPath: 'assets/svg/badges/badge_active_100.svg',
      color: Color(0xFF7C3AED),
    ),
    ProfileTitleSpec(
      id: 'perfect_sovereign',
      svgPath: 'assets/svg/badges/badge_perfect_30.svg',
      color: Color(0xFFD97706),
    ),
    ProfileTitleSpec(
      id: 'xp_titan',
      svgPath: 'assets/svg/badges/badge_xp_titan.svg',
      color: Color(0xFFF43F5E),
    ),
    ProfileTitleSpec(
      id: 'unbreakable',
      svgPath: 'assets/svg/badges/badge_streak_100.svg',
      color: Color(0xFFEF4444),
    ),
  ];

  static const List<AvatarFrameSpec> avatarFrames = [
    AvatarFrameSpec(
      id: 'classic',
      requiredLevel: 1,
      unlockSource: FrameUnlockSource.level,
      rarity: BadgeRarity.common,
      tierOrder: 10,
      gradientColors: [Color(0xFF94A3B8), Color(0xFF64748B)],
      glowColor: Color(0xFF94A3B8),
      svgPath: 'assets/svg/frames/frame_classic.svg',
    ),
    AvatarFrameSpec(
      id: 'pastel_bunny',
      requiredLevel: 2,
      unlockSource: FrameUnlockSource.level,
      rarity: BadgeRarity.common,
      tierOrder: 20,
      gradientColors: [Color(0xFFFBCFE8), Color(0xFFF472B6)],
      glowColor: Color(0xFFF472B6),
      svgPath: 'assets/svg/frames/frame_bunny_ribbon.svg',
    ),
    AvatarFrameSpec(
      id: 'ignite_spark',
      unlockSource: FrameUnlockSource.badge,
      requiredBadgeId: 'streak_3',
      rarity: BadgeRarity.common,
      tierOrder: 25,
      gradientColors: [Color(0xFFFACC15), Color(0xFFEA580C)],
      glowColor: Color(0xFFF97316),
      svgPath: 'assets/svg/frames/frame_ignite_spark.svg',
    ),
    AvatarFrameSpec(
      id: 'emerald_aura',
      requiredLevel: 3,
      unlockSource: FrameUnlockSource.level,
      rarity: BadgeRarity.common,
      tierOrder: 30,
      gradientColors: [Color(0xFF10B981), Color(0xFF06B6D4)],
      glowColor: Color(0xFF10B981),
      svgPath: 'assets/svg/frames/frame_emerald_aura.svg',
    ),
    AvatarFrameSpec(
      id: 'momentum_surge',
      unlockSource: FrameUnlockSource.badge,
      requiredBadgeId: 'streak_7',
      rarity: BadgeRarity.rare,
      tierOrder: 35,
      gradientColors: [Color(0xFFBEF264), Color(0xFF16A34A)],
      glowColor: Color(0xFF22C55E),
      svgPath: 'assets/svg/frames/frame_momentum_surge.svg',
    ),
    AvatarFrameSpec(
      id: 'solar_flare',
      requiredLevel: 5,
      unlockSource: FrameUnlockSource.level,
      rarity: BadgeRarity.rare,
      tierOrder: 40,
      gradientColors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
      glowColor: Color(0xFFF59E0B),
      svgPath: 'assets/svg/frames/frame_ember_claws.svg',
    ),
    AvatarFrameSpec(
      id: 'shield_of_resolve',
      unlockSource: FrameUnlockSource.badge,
      requiredBadgeId: 'social_beacon',
      rarity: BadgeRarity.rare,
      tierOrder: 45,
      gradientColors: [Color(0xFFF59E0B), Color(0xFF0EA5E9)],
      glowColor: Color(0xFF0EA5E9),
      svgPath: 'assets/svg/frames/frame_shield_resolve.svg',
    ),
    AvatarFrameSpec(
      id: 'royal_cobalt',
      requiredLevel: 8,
      unlockSource: FrameUnlockSource.level,
      rarity: BadgeRarity.rare,
      tierOrder: 50,
      gradientColors: [Color(0xFF3B82F6), Color(0xFF6366F1)],
      glowColor: Color(0xFF3B82F6),
      svgPath: 'assets/svg/frames/frame_royal_cobalt.svg',
    ),
    AvatarFrameSpec(
      id: 'routine_clockwork',
      unlockSource: FrameUnlockSource.weeklyQuests,
      requiredQuestsCount: 6,
      rarity: BadgeRarity.rare,
      tierOrder: 55,
      gradientColors: [Color(0xFFB45309), Color(0xFFA855F7)],
      glowColor: Color(0xFFA855F7),
      svgPath: 'assets/svg/frames/frame_routine_clockwork.svg',
    ),
    AvatarFrameSpec(
      id: 'focus_prism',
      unlockSource: FrameUnlockSource.badge,
      requiredBadgeId: 'active_30',
      rarity: BadgeRarity.rare,
      tierOrder: 60,
      gradientColors: [Color(0xFF22D3EE), Color(0xFF2563EB)],
      glowColor: Color(0xFF06B6D4),
      svgPath: 'assets/svg/frames/frame_focus_prism.svg',
    ),
    AvatarFrameSpec(
      id: 'cosmic_amethyst',
      requiredLevel: 12,
      unlockSource: FrameUnlockSource.level,
      rarity: BadgeRarity.epic,
      tierOrder: 65,
      gradientColors: [Color(0xFFA855F7), Color(0xFFEC4899)],
      glowColor: Color(0xFFA855F7),
      svgPath: 'assets/svg/frames/frame_cosmic_swirl.svg',
    ),
    AvatarFrameSpec(
      id: 'mastery_seals',
      unlockSource: FrameUnlockSource.badge,
      requiredBadgeId: 'perfect_14',
      rarity: BadgeRarity.epic,
      tierOrder: 75,
      gradientColors: [Color(0xFF6366F1), Color(0xFF38BDF8)],
      glowColor: Color(0xFF6366F1),
      svgPath: 'assets/svg/frames/frame_mastery_seals.svg',
    ),
    AvatarFrameSpec(
      id: 'willpower_blades',
      unlockSource: FrameUnlockSource.badge,
      requiredBadgeId: 'streak_30',
      rarity: BadgeRarity.epic,
      tierOrder: 85,
      gradientColors: [Color(0xFF94A3B8), Color(0xFF06B6D4)],
      glowColor: Color(0xFF22D3EE),
      svgPath: 'assets/svg/frames/frame_willpower_blades.svg',
    ),
    AvatarFrameSpec(
      id: 'mythic_prism',
      requiredLevel: 20,
      unlockSource: FrameUnlockSource.level,
      rarity: BadgeRarity.legendary,
      tierOrder: 90,
      gradientColors: [Color(0xFFFACC15), Color(0xFF06B6D4), Color(0xFFA855F7)],
      glowColor: Color(0xFFFACC15),
      svgPath: 'assets/svg/frames/frame_celestial_crown.svg',
    ),
    AvatarFrameSpec(
      id: 'apex_horizon',
      unlockSource: FrameUnlockSource.badge,
      requiredBadgeId: 'xp_titan',
      rarity: BadgeRarity.legendary,
      tierOrder: 100,
      gradientColors: [Color(0xFFF472B6), Color(0xFF2DD4BF)],
      glowColor: Color(0xFF2DD4BF),
      svgPath: 'assets/svg/frames/frame_apex_horizon.svg',
    ),
    AvatarFrameSpec(
      id: 'legend_crest',
      unlockSource: FrameUnlockSource.badge,
      requiredBadgeId: 'streak_100',
      rarity: BadgeRarity.legendary,
      tierOrder: 110,
      gradientColors: [Color(0xFFFACC15), Color(0xFFDC2626)],
      glowColor: Color(0xFFFACC15),
      svgPath: 'assets/svg/frames/frame_legend_crest.svg',
    ),
  ];

  static bool isTitleUnlocked(String titleId, UserProfileEntity profile) {
    switch (titleId) {
      case 'rookie':
        return true;
      case 'habit_builder':
        return profile.totalActiveDays >= 7 || profile.level >= 2;
      case 'streak_warrior':
        return profile.bestStreak >= 7 || profile.currentStreak >= 7;
      case 'perfectionist':
        return profile.perfectDaysCount >= 5;
      case 'weekly_titan':
        return profile.weeklyXp >= 350 ||
            profile.league.index >= LeagueTier.gold.index;
      case 'social_beacon':
        return profile.cheerCount >= 5 ||
            profile.league.index >= LeagueTier.platinum.index;
      case 'diamond_elite':
        return profile.league == LeagueTier.diamond || profile.level >= 10;
      case 'century_legend':
        return profile.bestStreak >= 30 || profile.totalXp >= 2000;
      case 'active_centurion':
        return profile.totalActiveDays >= 100;
      case 'perfect_sovereign':
        return profile.perfectDaysCount >= 30;
      case 'xp_titan':
        return profile.totalXp >= 5000;
      case 'unbreakable':
        return profile.bestStreak >= 100 ||
            profile.currentStreak >= 100 ||
            profile.totalXp >= 10000;
      default:
        return false;
    }
  }

  static List<ProfileTitleSpec> unlockedTitlesFor(UserProfileEntity profile) {
    return titles.where((t) => isTitleUnlocked(t.id, profile)).toList();
  }

  static ProfileTitleSpec? titleById(String? id) {
    if (id == null) return null;
    for (final t in titles) {
      if (t.id == id) return t;
    }
    return null;
  }

  static bool isFrameUnlocked(String frameId, int level) {
    final spec = frameById(frameId);
    if (spec == null) return false;
    if (spec.unlockSource != FrameUnlockSource.level) return false;
    return level >= spec.requiredLevel;
  }

  static bool isFrameUnlockedForProfile(
    String frameId,
    UserProfileEntity profile,
  ) {
    final spec = frameById(frameId);
    if (spec == null) return false;
    switch (spec.unlockSource) {
      case FrameUnlockSource.level:
        return profile.level >= spec.requiredLevel;
      case FrameUnlockSource.badge:
        final badgeId = spec.requiredBadgeId;
        if (badgeId == null) return false;
        return profile.badges.any((b) => b.id == badgeId && b.isUnlocked) ||
            profile.streakMilestones.any(
              (m) => m.id == badgeId && m.isUnlocked,
            );
      case FrameUnlockSource.weeklyQuests:
        final completedCount = profile.weeklyQuests
            .where((q) => q.isCompleted)
            .length;
        return completedCount >= spec.requiredQuestsCount;
    }
  }

  static ({int current, int target, double progress}) frameProgressForProfile(
    String frameId,
    UserProfileEntity profile,
  ) {
    final spec = frameById(frameId);
    if (spec == null) {
      return (current: 0, target: 1, progress: 0.0);
    }
    switch (spec.unlockSource) {
      case FrameUnlockSource.level:
        final target = spec.requiredLevel;
        final current = profile.level.clamp(0, target);
        return (
          current: current,
          target: target,
          progress: target <= 0 ? 1.0 : (current / target).clamp(0.0, 1.0),
        );
      case FrameUnlockSource.badge:
        final badgeId = spec.requiredBadgeId;
        BadgeEntity? match;
        for (final b in [...profile.badges, ...profile.streakMilestones]) {
          if (b.id == badgeId) {
            match = b;
            break;
          }
        }
        if (match == null) {
          return (current: 0, target: 1, progress: 0.0);
        }
        return (
          current: match.currentValue,
          target: match.targetValue,
          progress: match.progress,
        );
      case FrameUnlockSource.weeklyQuests:
        final target = spec.requiredQuestsCount;
        final current = profile.weeklyQuests
            .where((q) => q.isCompleted)
            .length
            .clamp(0, target);
        return (
          current: current,
          target: target,
          progress: target <= 0 ? 1.0 : (current / target).clamp(0.0, 1.0),
        );
    }
  }

  static AvatarFrameSpec? frameById(String? id) {
    if (id == null) return null;
    for (final f in avatarFrames) {
      if (f.id == id) return f;
    }
    return null;
  }

  static AvatarFrameSpec? frameUnlockedByBadge(String badgeId) {
    for (final f in avatarFrames) {
      if (f.unlockSource == FrameUnlockSource.badge &&
          f.requiredBadgeId == badgeId) {
        return f;
      }
    }
    return null;
  }

  static List<AvatarFrameSpec> unlockedFramesForLevel(int level) {
    return avatarFrames
        .where(
          (f) =>
              f.unlockSource == FrameUnlockSource.level &&
              level >= f.requiredLevel,
        )
        .toList();
  }

  static List<AvatarFrameSpec> unlockedFramesForProfile(
    UserProfileEntity profile,
  ) {
    return avatarFrames
        .where((f) => isFrameUnlockedForProfile(f.id, profile))
        .toList();
  }

  static AvatarFrameSpec highestUnlockedFrameForLevel(int level) {
    AvatarFrameSpec best = avatarFrames.first;
    for (final f in avatarFrames) {
      if (f.unlockSource == FrameUnlockSource.level &&
          level >= f.requiredLevel &&
          f.tierOrder >= best.tierOrder) {
        best = f;
      }
    }
    return best;
  }

  static AvatarFrameSpec highestUnlockedFrameForProfile(
    UserProfileEntity profile,
  ) {
    AvatarFrameSpec best = avatarFrames.first;
    for (final f in avatarFrames) {
      if (isFrameUnlockedForProfile(f.id, profile) &&
          f.tierOrder >= best.tierOrder) {
        best = f;
      }
    }
    return best;
  }

  /// Resolves the active avatar frame when only [level] is known (e.g. peers on
  /// leaderboard): when [trustEquippedId] is true, any valid [equippedFrameId]
  /// is honored even if it is an achievement-unlocked frame.
  static AvatarFrameSpec resolveFrame(
    String? equippedFrameId,
    int level, {
    bool trustEquippedId = false,
  }) {
    if (equippedFrameId != null) {
      final spec = frameById(equippedFrameId);
      if (spec != null &&
          (trustEquippedId ||
              (spec.unlockSource == FrameUnlockSource.level &&
                  level >= spec.requiredLevel))) {
        return spec;
      }
    }
    return highestUnlockedFrameForLevel(level);
  }

  /// Resolves the active avatar frame against the full [profile], auto-selecting
  /// the highest-tier unlocked frame across levels and achievements when
  /// [equippedFrameId] is null.
  static AvatarFrameSpec resolveFrameForProfile(
    UserProfileEntity profile, {
    String? overrideFrameId,
  }) {
    final targetId = overrideFrameId ?? profile.equippedFrameId;
    if (targetId != null) {
      final spec = frameById(targetId);
      if (spec != null && isFrameUnlockedForProfile(spec.id, profile)) {
        return spec;
      }
    }
    return highestUnlockedFrameForProfile(profile);
  }

  /// Generates a deterministic 8-character friend code (e.g. `HT4K9M2P`) from [uid].
  static String friendCodeForUid(String uid) {
    final clean = uid.trim();
    if (clean.isEmpty || clean == 'guest') {
      return 'HTGUEST0';
    }
    const alphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
    int hash = 0x811c9dc5;
    for (final codeUnit in clean.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    final buffer = StringBuffer('HT');
    int value = hash;
    for (int i = 0; i < 6; i++) {
      buffer.write(alphabet[value % alphabet.length]);
      value = (value ~/ alphabet.length) ^ ((i + 1) * 131 + hash);
      if (value < 0) value = -value;
    }
    return buffer.toString();
  }
}
