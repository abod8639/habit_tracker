import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/profile_customization.dart';
import '../../../../domain/entities/user_profile_entity.dart';
import '../../../helpers/profile_customization_visuals.dart';
import '../../profile_ui_helpers.dart';
import 'radial_treasure_halo.dart';

class FrameTreasureInspectDialog extends StatelessWidget {
  final UserProfileEntity profile;
  final AvatarFrameSpec frame;
  final bool unlocked;
  final bool selected;
  final String requirementLabel;
  final ({int current, int target, double progress}) progressData;
  final Animation<double> auraAnimation;
  final VoidCallback onApply;

  const FrameTreasureInspectDialog({
    super.key,
    required this.profile,
    required this.frame,
    required this.unlocked,
    required this.selected,
    required this.requirementLabel,
    required this.progressData,
    required this.auraAnimation,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final rarityColor = ProfileUiHelpers.rarityColor(frame.rarity);
    final rarityLabel = ProfileUiHelpers.rarityLabel(context, frame.rarity);
    final glowColor = ProfileCustomizationVisuals.frameGlowColor(frame.id);
    final gradientColors =
        ProfileCustomizationVisuals.frameGradientColors(frame.id);
    final secondaryColor =
        gradientColors.length > 1 ? gradientColors[1] : glowColor;

    return Dialog(
      backgroundColor: AppColors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 360),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: AppRadius.dialogRadius,
          gradient: ThemeUtils.softGradient(
            baseColor: theme.cardColor,
            isDark: isDark,
          ),
          border: Border.all(
            color: rarityColor.withValues(alpha: isDark ? 0.55 : 0.38),
            width: 1.5,
          ),
          boxShadow: [
            ...AppShadows.softCard(isDark: isDark),
            ...AppShadows.bloom(
              color: glowColor,
              isDark: isDark,
              blur: 18,
              spread: 0.6,
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 154,
                height: 154,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: auraAnimation,
                      builder: (_, _) {
                        final pulse = auraAnimation.value;
                        return Transform.scale(
                          scale: 0.94 + (pulse * 0.10),
                          child: RadialTreasureHalo(
                            primaryColor: glowColor,
                            secondaryColor: secondaryColor,
                            alpha: (isDark ? 0.40 : 0.26) + (pulse * 0.12),
                            size: 154,
                          ),
                        );
                      },
                    ),
                    FramedProfileAvatar(
                      displayName: profile.displayName,
                      photoUrl: profile.photoUrl,
                      level: profile.level,
                      equippedFrameId: frame.id,
                      league: profile.league,
                      size: 108,
                      showLeagueCrest: false,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                ProfileUiHelpers.frameLabel(context, frame.id),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  NeuChip(label: rarityLabel, color: rarityColor),
                  NeuChip(
                    label: unlocked
                        ? l10n.badgeUnlockedStatus
                        : l10n.badgeLockedStatus,
                    icon: unlocked
                        ? Icons.verified_rounded
                        : Icons.lock_rounded,
                    color: unlocked
                        ? context.appColors.success
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              NeuSurface(
                depth: NeuDepth.inset,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                borderRadius: AppRadius.wellRadius,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.profileLockedItemHint(requirementLabel),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    if (progressData.target > 1) ...[
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${progressData.current} / ${progressData.target}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: rarityColor,
                            ),
                          ),
                          Text(
                            '${(progressData.progress * 100).round()}%',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: rarityColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      NeumorphicProgressBar(
                        value: progressData.progress,
                        height: 8,
                        accentColor: rarityColor,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (unlocked && !selected) ...[
                NeumorphicButton(
                  text: l10n.tapToApply,
                  accentColor: glowColor,
                  height: 46,
                  onPressed: onApply,
                ),
                const SizedBox(height: 8),
              ] else if (unlocked && selected) ...[
                NeuChip(
                  label: l10n.currentlySelected,
                  icon: Icons.check_circle_rounded,
                  color: glowColor,
                ),
                const SizedBox(height: 8),
              ],
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.close),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
