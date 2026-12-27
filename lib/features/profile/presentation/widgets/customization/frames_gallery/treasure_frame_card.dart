import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/badge_entity.dart';
import '../../../../domain/entities/profile_customization.dart';
import '../../../../domain/entities/user_profile_entity.dart';
import '../../../helpers/profile_customization_visuals.dart';
import '../../profile_ui_helpers.dart';
import 'radial_treasure_halo.dart';

class TreasureFrameCard extends StatefulWidget {
  final UserProfileEntity profile;
  final AvatarFrameSpec frame;
  final bool unlocked;
  final bool selected;
  final String requirementLabel;
  final ({int current, int target, double progress}) progressData;
  final Animation<double> auraAnimation;
  final VoidCallback onTap;
  final VoidCallback onInspect;

  const TreasureFrameCard({
    super.key,
    required this.profile,
    required this.frame,
    required this.unlocked,
    required this.selected,
    required this.requirementLabel,
    required this.progressData,
    required this.auraAnimation,
    required this.onTap,
    required this.onInspect,
  });

  @override
  State<TreasureFrameCard> createState() => _TreasureFrameCardState();
}

class _TreasureFrameCardState extends State<TreasureFrameCard> {
  bool _isPressed = false;

  bool get _hasLivingAura =>
      widget.selected ||
      (widget.unlocked &&
          (widget.frame.rarity == BadgeRarity.legendary ||
              widget.frame.rarity == BadgeRarity.epic));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final rarityColor = ProfileUiHelpers.rarityColor(widget.frame.rarity);
    final glowColor = ProfileCustomizationVisuals.frameGlowColor(
      widget.frame.id,
    );
    final gradientColors = ProfileCustomizationVisuals.frameGradientColors(
      widget.frame.id,
    );
    final secondaryColor =
        gradientColors.length > 1 ? gradientColors[1] : glowColor;

    final Color borderColor;
    final double borderWidth;
    if (widget.selected) {
      borderColor = glowColor.withValues(alpha: isDark ? 0.90 : 0.78);
      borderWidth = 2.0;
    } else if (widget.unlocked) {
      borderColor = rarityColor.withValues(alpha: isDark ? 0.42 : 0.28);
      borderWidth = 1.2;
    } else {
      borderColor = rarityColor.withValues(alpha: isDark ? 0.20 : 0.14);
      borderWidth = 1.0;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      onLongPress: widget.onInspect,
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.fromLTRB(11, 10, 11, 11),
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardRadius,
            color: widget.unlocked
                ? null
                : ThemeUtils.debossedSurfaceColor(theme.cardColor, isDark),
            gradient: widget.unlocked
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.alphaBlend(
                        glowColor.withValues(
                          alpha: widget.selected
                              ? (isDark ? 0.18 : 0.10)
                              : (isDark ? 0.10 : 0.05),
                        ),
                        theme.cardColor,
                      ),
                      theme.cardColor,
                    ],
                  )
                : LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.alphaBlend(
                        rarityColor.withValues(alpha: isDark ? 0.06 : 0.03),
                        ThemeUtils.debossedSurfaceColor(
                          theme.cardColor,
                          isDark,
                        ),
                      ),
                      ThemeUtils.debossedSurfaceColor(theme.cardColor, isDark),
                    ],
                  ),
            border: Border.all(color: borderColor, width: borderWidth),
            boxShadow: [
              if (widget.unlocked)
                ...AppShadows.softCard(isDark: isDark)
              else
                ...AppShadows.insetWell(isDark: isDark),
              if (widget.selected)
                ...AppShadows.bloom(
                  color: glowColor,
                  isDark: isDark,
                  blur: 14,
                  spread: 0.6,
                ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.pillRadius,
                        color: rarityColor.withValues(
                          alpha: widget.unlocked
                              ? (isDark ? 0.20 : 0.12)
                              : (isDark ? 0.12 : 0.07),
                        ),
                        border: Border.all(
                          color: rarityColor.withValues(
                            alpha: widget.unlocked ? 0.42 : 0.20,
                          ),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: rarityColor,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              ProfileUiHelpers.rarityLabel(
                                context,
                                widget.frame.rarity,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: widget.unlocked
                                    ? rarityColor
                                    : rarityColor.withValues(alpha: 0.82),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  if (widget.selected)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 19,
                      color: glowColor,
                    )
                  else if (widget.unlocked)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onInspect,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colorScheme.onSurface.withValues(
                            alpha: isDark ? 0.08 : 0.05,
                          ),
                        ),
                        child: Icon(
                          Icons.zoom_in_rounded,
                          size: 14,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colorScheme.onSurface.withValues(
                          alpha: isDark ? 0.10 : 0.06,
                        ),
                      ),
                      child: Icon(
                        Icons.lock_rounded,
                        size: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 96,
                height: 96,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (_hasLivingAura)
                      AnimatedBuilder(
                        animation: widget.auraAnimation,
                        builder: (_, _) {
                          final pulse = widget.auraAnimation.value;
                          final scale = 0.94 + (pulse * 0.10);
                          final alphaBoost = pulse * 0.10;
                          return Transform.scale(
                            scale: scale,
                            child: RadialTreasureHalo(
                              primaryColor: glowColor,
                              secondaryColor: secondaryColor,
                              alpha: (isDark ? 0.34 : 0.22) + alphaBoost,
                              size: 96,
                            ),
                          );
                        },
                      )
                    else
                      RadialTreasureHalo(
                        primaryColor: glowColor,
                        secondaryColor: secondaryColor,
                        alpha: widget.unlocked
                            ? (isDark ? 0.24 : 0.15)
                            : (isDark ? 0.14 : 0.09),
                        size: 92,
                      ),
                    Opacity(
                      opacity: widget.unlocked ? 1.0 : 0.90,
                      child: FramedProfileAvatar(
                        displayName: widget.profile.displayName,
                        photoUrl: widget.profile.photoUrl,
                        level: widget.profile.level,
                        equippedFrameId: widget.frame.id,
                        league: widget.profile.league,
                        size: 70,
                        showLeagueCrest: false,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    ProfileUiHelpers.frameLabel(context, widget.frame.id),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      height: 1.15,
                      color: widget.unlocked
                          ? colorScheme.onSurface
                          : colorScheme.onSurface.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.selected
                        ? l10n.currentlySelected
                        : widget.requirementLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10.5,
                      fontWeight: widget.selected
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: widget.selected
                          ? glowColor
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (!widget.unlocked && widget.progressData.target > 1) ...[
                    const SizedBox(height: 6),
                    NeumorphicProgressBar(
                      value: widget.progressData.progress,
                      height: 4.5,
                      accentColor: rarityColor,
                    ),
                  ] else ...[
                    const SizedBox(height: 2),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
