import 'package:material_ui/material_ui.dart';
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

class AvatarFrameSpec {
  final String id;
  final int requiredLevel;
  final List<Color> gradientColors;
  final Color glowColor;
  final String svgPath;

  const AvatarFrameSpec({
    required this.id,
    required this.requiredLevel,
    required this.gradientColors,
    required this.glowColor,
    required this.svgPath,
  });
}

/// Domain catalog & deterministic unlock rules for competitive profile titles,
/// level-unlocked avatar frames, pinned showcase badges, and deterministic friend codes.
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
      id: 'diamond_elite',
      svgPath: 'assets/svg/badges/league_diamond.svg',
      color: Color(0xFF8B5CF6),
    ),
    ProfileTitleSpec(
      id: 'century_legend',
      svgPath: 'assets/svg/badges/badge_xp_master.svg',
      color: Color(0xFFEC4899),
    ),
  ];

  static const List<AvatarFrameSpec> avatarFrames = [
    AvatarFrameSpec(
      id: 'classic',
      requiredLevel: 1,
      gradientColors: [Color(0xFF94A3B8), Color(0xFF64748B)],
      glowColor: Color(0xFF94A3B8),
      svgPath: 'assets/svg/frames/frame_classic.svg',
    ),
    AvatarFrameSpec(
      id: 'pastel_bunny',
      requiredLevel: 2,
      gradientColors: [Color(0xFFFBCFE8), Color(0xFFF472B6)],
      glowColor: Color(0xFFF472B6),
      svgPath: 'assets/svg/frames/frame_bunny_ribbon.svg',
    ),
    AvatarFrameSpec(
      id: 'emerald_aura',
      requiredLevel: 3,
      gradientColors: [Color(0xFF10B981), Color(0xFF06B6D4)],
      glowColor: Color(0xFF10B981),
      svgPath: 'assets/svg/frames/frame_emerald_aura.svg',
    ),
    AvatarFrameSpec(
      id: 'solar_flare',
      requiredLevel: 5,
      gradientColors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
      glowColor: Color(0xFFF59E0B),
      svgPath: 'assets/svg/frames/frame_ember_claws.svg',
    ),
    AvatarFrameSpec(
      id: 'royal_cobalt',
      requiredLevel: 8,
      gradientColors: [Color(0xFF3B82F6), Color(0xFF6366F1)],
      glowColor: Color(0xFF3B82F6),
      svgPath: 'assets/svg/frames/frame_royal_cobalt.svg',
    ),
    AvatarFrameSpec(
      id: 'cosmic_amethyst',
      requiredLevel: 12,
      gradientColors: [Color(0xFFA855F7), Color(0xFFEC4899)],
      glowColor: Color(0xFFA855F7),
      svgPath: 'assets/svg/frames/frame_cosmic_swirl.svg',
    ),
    AvatarFrameSpec(
      id: 'mythic_prism',
      requiredLevel: 20,
      gradientColors: [Color(0xFFFACC15), Color(0xFF06B6D4), Color(0xFFA855F7)],
      glowColor: Color(0xFFFACC15),
      svgPath: 'assets/svg/frames/frame_celestial_crown.svg',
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
      case 'diamond_elite':
        return profile.league == LeagueTier.diamond || profile.level >= 10;
      case 'century_legend':
        return profile.bestStreak >= 30 || profile.totalXp >= 2000;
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
    return level >= spec.requiredLevel;
  }

  static AvatarFrameSpec? frameById(String? id) {
    if (id == null) return null;
    for (final f in avatarFrames) {
      if (f.id == id) return f;
    }
    return null;
  }

  static List<AvatarFrameSpec> unlockedFramesForLevel(int level) {
    return avatarFrames.where((f) => level >= f.requiredLevel).toList();
  }

  static AvatarFrameSpec highestUnlockedFrameForLevel(int level) {
    AvatarFrameSpec best = avatarFrames.first;
    for (final f in avatarFrames) {
      if (level >= f.requiredLevel) {
        best = f;
      }
    }
    return best;
  }

  /// Resolves the active avatar frame: uses [equippedFrameId] when valid and
  /// unlocked at [level], otherwise automatically upgrades to the highest
  /// frame unlocked at [level].
  static AvatarFrameSpec resolveFrame(String? equippedFrameId, int level) {
    if (equippedFrameId != null) {
      final spec = frameById(equippedFrameId);
      if (spec != null && level >= spec.requiredLevel) {
        return spec;
      }
    }
    return highestUnlockedFrameForLevel(level);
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
