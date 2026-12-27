import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/profile_customization.dart';
import '../../../../domain/entities/user_profile_entity.dart';
import '../../profile_ui_helpers.dart';

class AutoFrameBannerCard extends StatefulWidget {
  final UserProfileEntity profile;
  final AvatarFrameSpec highestAutoFrame;
  final bool selected;
  final VoidCallback onTap;

  const AutoFrameBannerCard({
    super.key,
    required this.profile,
    required this.highestAutoFrame,
    required this.selected,
    required this.onTap,
  });

  @override
  State<AutoFrameBannerCard> createState() => _AutoFrameBannerCardState();
}

class _AutoFrameBannerCardState extends State<AutoFrameBannerCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final primary = colorScheme.primary;
    final rarityColor = ProfileUiHelpers.rarityColor(
      widget.highestAutoFrame.rarity,
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardRadius,
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                primary.withValues(
                  alpha: widget.selected
                      ? (isDark ? 0.18 : 0.11)
                      : (isDark ? 0.08 : 0.04),
                ),
                theme.cardColor,
              ],
            ),
            border: Border.all(
              color: widget.selected
                  ? primary.withValues(alpha: isDark ? 0.75 : 0.60)
                  : ThemeUtils.subtleBorderColor(isDark),
              width: widget.selected ? 1.8 : 1.0,
            ),
            boxShadow: [
              ...AppShadows.softCard(isDark: isDark),
              if (widget.selected)
                ...AppShadows.bloom(
                  color: primary,
                  isDark: isDark,
                  blur: 10,
                  spread: 0.4,
                ),
            ],
          ),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 66,
                    height: 66,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          primary.withValues(alpha: isDark ? 0.28 : 0.18),
                          AppColors.transparent,
                        ],
                      ),
                    ),
                  ),
                  FramedProfileAvatar(
                    displayName: widget.profile.displayName,
                    photoUrl: widget.profile.photoUrl,
                    level: widget.profile.level,
                    equippedFrameId: widget.highestAutoFrame.id,
                    league: widget.profile.league,
                    size: 52,
                    showLeagueCrest: false,
                  ),
                  PositionedDirectional(
                    end: -2,
                    bottom: -2,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: primary,
                        border: Border.all(
                          color: theme.cardColor,
                          width: 1.5,
                        ),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        size: 11,
                        color: AppColors.onAccentLight,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            l10n.profileFrameAutoLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            ProfileUiHelpers.frameLabel(
                              context,
                              widget.highestAutoFrame.id,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: rarityColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (widget.selected)
                Icon(
                  Icons.check_circle_rounded,
                  color: primary,
                  size: 24,
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.pillRadius,
                    color: primary.withValues(alpha: isDark ? 0.18 : 0.10),
                  ),
                  child: Text(
                    l10n.tapToApply,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
