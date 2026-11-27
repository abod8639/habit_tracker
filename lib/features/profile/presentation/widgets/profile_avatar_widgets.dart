import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/league_tier.dart';
import '../../domain/entities/profile_customization.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../helpers/profile_customization_visuals.dart';
import '../helpers/profile_metadata_helpers.dart';

/// Multi-layered Neumorphic SVG medallion with rarity aura and locked/unlocked states.
class SvgBadgeEmblem extends StatelessWidget {
  final String svgPath;
  final Color accentColor;
  final double size;
  final bool isUnlocked;
  final double progress;
  final bool showProgressRing;

  const SvgBadgeEmblem({
    super.key,
    required this.svgPath,
    required this.accentColor,
    this.size = 56,
    this.isUnlocked = true,
    this.progress = 1.0,
    this.showProgressRing = false,
  });

  static const ColorFilter _grayscaleFilter = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 0.45, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = context.isDark;
    final appColors = context.appColors;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isUnlocked
                  ? RadialGradient(
                      colors: [
                        accentColor.withValues(alpha: isDark ? 0.28 : 0.18),
                        ThemeUtils.surfaceGradientEnd(theme.cardColor, isDark),
                      ],
                    )
                  : null,
              color: isUnlocked ? null : appColors.debossedSurface,
              border: Border.all(
                color: isUnlocked
                    ? accentColor.withValues(alpha: isDark ? 0.70 : 0.55)
                    : appColors.subtleBorder,
                width: isUnlocked ? 1.8 : 1.0,
              ),
              boxShadow: isUnlocked
                  ? AppShadows.bloom(
                      color: accentColor,
                      isDark: isDark,
                      blur: 6,
                      spread: 0.9,
                    )
                  : AppShadows.wellDual(isDark: isDark),
            ),
          ),
          if (showProgressRing && !isUnlocked)
            SizedBox(
              width: size - 3,
              height: size - 3,
              child: CircularProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                strokeWidth: 2.4,
                backgroundColor: theme.colorScheme.onSurface.withValues(
                  alpha: 0.08,
                ),
                valueColor: AlwaysStoppedAnimation<Color>(
                  accentColor.withValues(alpha: 0.65),
                ),
              ),
            ),
          ClipOval(
            child: ColorFiltered(
              colorFilter: isUnlocked
                  ? const ColorFilter.mode(
                      AppColors.transparent,
                      BlendMode.dst,
                    )
                  : _grayscaleFilter,
              child: SvgPicture.asset(
                svgPath,
                width: size * 0.72,
                height: size * 0.72,
              ),
            ),
          ),
          if (!isUnlocked)
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: Container(
                width: size * 0.34,
                height: size * 0.34,
                padding: EdgeInsets.all(size * 0.06),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.cardColor,
                  border: Border.all(
                    color: appColors.subtleBorder,
                    width: 1,
                  ),
                  boxShadow: AppShadows.dotIndicator(isDark: isDark),
                ),
                child: SvgPicture.asset(
                  ProfileUiHelpers.lockSvg,
                  colorFilter: ColorFilter.mode(
                    theme.colorScheme.onSurfaceVariant,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tactile Neumorphic pill displaying a full-color multi-gradient SVG.
class SvgNeuPill extends StatelessWidget {
  final String label;
  final String svgPath;
  final Color color;
  final double fontSize;
  final double iconSize;

  const SvgNeuPill({
    super.key,
    required this.label,
    required this.svgPath,
    required this.color,
    this.fontSize = 11,
    this.iconSize = 18,
  });

  @override
  Widget build(BuildContext context) {
    return NeuSurface(
      depth: NeuDepth.inset,
      borderRadius: AppRadius.pillRadius,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            svgPath,
            width: iconSize,
            height: iconSize,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable Neumorphic section header with a full-color SVG emblem orb.
class SvgSectionHeader extends StatelessWidget {
  final String svgPath;
  final Color accentColor;
  final String title;
  final Widget? trailing;

  const SvgSectionHeader({
    super.key,
    required this.svgPath,
    required this.accentColor,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = context.isDark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            Container(
              width: 40,
              height: 40,
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: ThemeUtils.softGradient(
                  baseColor: theme.cardColor,
                  isDark: isDark,
                ),
                border: Border.all(
                  color: accentColor.withValues(alpha: isDark ? 0.45 : 0.35),
                  width: 1.2,
                ),
                boxShadow: AppShadows.dotIndicator(isDark: isDark),
              ),
              child: SvgPicture.asset(svgPath),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.2,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: constraints.maxWidth * 0.48,
                ),
                child: trailing!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Streak Medallion with unlocked gold rim, next-target silhouette, or mystery orb.
class RedditStreakMedallion extends StatelessWidget {
  final String svgPath;
  final double size;
  final bool isUnlocked;
  final bool isNextTarget;

  const RedditStreakMedallion({
    super.key,
    required this.svgPath,
    this.size = 96,
    required this.isUnlocked,
    this.isNextTarget = false,
  });

  static const ColorFilter _silhouetteFilter = ColorFilter.matrix(<double>[
    0.08, 0.08, 0.08, 0, 28,
    0.08, 0.08, 0.08, 0, 32,
    0.08, 0.08, 0.08, 0, 38,
    0, 0, 0, 0.85, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final appColors = context.appColors;

    if (isUnlocked) {
      return Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.055),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.yellowGold,
              AppColors.warningDark,
              AppColors.warningLight,
            ],
          ),
          boxShadow: [
            ...AppShadows.bloom(
              color: AppColors.warningDark,
              isDark: isDark,
              blur: 8,
              spread: 0.9,
            ),
            ...AppShadows.softCard(isDark: isDark),
          ],
        ),
        child: Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.darkFrameBase,
          ),
          clipBehavior: Clip.antiAlias,
          child: SvgPicture.asset(
            svgPath,
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.05),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: appColors.debossedSurface,
        border: Border.all(
          color: isNextTarget
              ? AppColors.streakFlame.withValues(alpha: 0.45)
              : appColors.subtleBorder,
          width: isNextTarget ? 1.6 : 1.1,
        ),
        boxShadow: AppShadows.wellDual(isDark: isDark),
      ),
      child: ClipOval(
        child: isNextTarget
            ? ColorFiltered(
                colorFilter: _silhouetteFilter,
                child: SvgPicture.asset(
                  svgPath,
                  fit: BoxFit.cover,
                ),
              )
            : SvgPicture.asset(
                ProfileUiHelpers.mysterySvg,
                fit: BoxFit.cover,
              ),
      ),
    );
  }
}

/// Avatar wrapped in a level/achievement-unlocked SVG frame + optional league crest badge.
class FramedProfileAvatar extends StatelessWidget {
  final String displayName;
  final String? photoUrl;
  final int level;
  final String? equippedFrameId;
  final UserProfileEntity? profile;
  final LeagueTier league;
  final double size;
  final bool showLeagueCrest;

  const FramedProfileAvatar({
    super.key,
    required this.displayName,
    this.photoUrl,
    required this.level,
    this.equippedFrameId,
    this.profile,
    required this.league,
    this.size = 78,
    this.showLeagueCrest = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = context.isDark;
    final appColors = context.appColors;
    final leagueMeta = ProfileUiHelpers.leagueMeta(context, league);
    final frame = profile != null
        ? ProfileCustomization.resolveFrameForProfile(
            profile!,
            overrideFrameId: equippedFrameId,
          )
        : ProfileCustomization.resolveFrame(
            equippedFrameId,
            level,
            trustEquippedId: true,
          );
    final Color glow = frame.id == 'classic'
        ? leagueMeta.color
        : ProfileCustomizationVisuals.frameGlowColor(frame.id);

    final double innerDiameter = size * 0.90;
    final double overlaySize = size * 1.32;
    final double overlayOffset = (size - overlaySize) / 2;
    final cleanPhotoUrl = photoUrl?.trim();
    final hasPhoto = cleanPhotoUrl != null && cleanPhotoUrl.isNotEmpty;

    Widget buildInitialsFallback() {
      return Center(
        child: Text(
          ProfileUiHelpers.initialsFor(displayName),
          style:
              (size >= 60
                      ? theme.textTheme.titleLarge
                      : theme.textTheme.labelLarge)
                  ?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: glow,
                  ),
        ),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: innerDiameter,
            height: innerDiameter,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: appColors.debossedSurface,
              boxShadow: AppShadows.bloom(
                color: glow,
                isDark: isDark,
                blur: size >= 60 ? 10 : 5,
                spread: 0.25,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: hasPhoto
                ? CachedNetworkImage(
                    imageUrl: cleanPhotoUrl,
                    fit: BoxFit.cover,
                    width: innerDiameter,
                    height: innerDiameter,
                    placeholder: (_, _) => buildInitialsFallback(),
                    errorWidget: (_, _, _) => buildInitialsFallback(),
                  )
                : buildInitialsFallback(),
          ),
          Positioned(
            left: overlayOffset,
            top: overlayOffset,
            width: overlaySize,
            height: overlaySize,
            child: IgnorePointer(
              child: SvgPicture.asset(
                frame.svgPath,
                width: overlaySize,
                height: overlaySize,
              ),
            ),
          ),
          if (showLeagueCrest)
            PositionedDirectional(
              end: -2,
              bottom: -2,
              child: Container(
                width: size * 0.36,
                height: size * 0.36,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.cardColor,
                  border: Border.all(
                    color: leagueMeta.color.withValues(alpha: 0.7),
                    width: 1.4,
                  ),
                  boxShadow: AppShadows.dotIndicator(isDark: isDark),
                ),
                child: SvgPicture.asset(leagueMeta.svgPath),
              ),
            ),
        ],
      ),
    );
  }
}
