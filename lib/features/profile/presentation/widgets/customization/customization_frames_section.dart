import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_pill_toggle.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/profile_customization.dart';
import '../../../domain/entities/user_profile_entity.dart';
import '../profile_ui_helpers.dart';

/// Filterable avatar frame selector supporting Auto mode, level frames,
/// and achievement frames.
class CustomizationFramesSection extends StatelessWidget {
  final UserProfileEntity profile;
  final String? selectedFrameId;
  final int filterIndex;
  final ValueChanged<int> onFilterChanged;
  final ValueChanged<String?> onSelectFrame;
  final ValueChanged<String> onLockedTap;

  const CustomizationFramesSection({
    super.key,
    required this.profile,
    required this.selectedFrameId,
    required this.filterIndex,
    required this.onFilterChanged,
    required this.onSelectFrame,
    required this.onLockedTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = S.of(context);
    final highestAutoFrame = ProfileCustomization.highestUnlockedFrameForProfile(
      profile,
    );

    final filteredFrames = ProfileCustomization.avatarFrames.where((frame) {
      if (filterIndex == 1) return !frame.isAchievementFrame;
      if (filterIndex == 2) return frame.isAchievementFrame;
      return true;
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.profileFramesSection,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        NeumorphicPillToggle(
          options: [
            l10n.profileFramesFilterAll,
            l10n.profileFramesFilterLevel,
            l10n.profileFramesFilterAchievements,
          ],
          selectedIndex: filterIndex,
          onSelect: onFilterChanged,
          isExpanded: true,
          height: 34,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            if (filterIndex == 0)
              _AutoFrameChip(
                highestAutoFrame: highestAutoFrame,
                selected: selectedFrameId == null,
                primaryColor: colorScheme.primary,
                onTap: () => onSelectFrame(null),
              ),
            ...filteredFrames.map((frame) {
              final unlocked = ProfileCustomization.isFrameUnlockedForProfile(
                frame.id,
                profile,
              );
              final reqLabel = ProfileUiHelpers.frameUnlockRequirementLabel(
                context,
                frame,
              );
              final progressData = ProfileCustomization.frameProgressForProfile(
                frame.id,
                profile,
              );
              return _FrameOptionChip(
                frame: frame,
                unlocked: unlocked,
                selected: selectedFrameId == frame.id,
                requirementLabel: reqLabel,
                progressData: progressData,
                onTap: unlocked
                    ? () => onSelectFrame(frame.id)
                    : () => onLockedTap(reqLabel),
              );
            }),
          ],
        ),
      ],
    );
  }
}

class _AutoFrameChip extends StatelessWidget {
  final AvatarFrameSpec highestAutoFrame;
  final bool selected;
  final Color primaryColor;
  final VoidCallback onTap;

  const _AutoFrameChip({
    required this.highestAutoFrame,
    required this.selected,
    required this.primaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = S.of(context);

    return NeuSurface(
      depth: selected ? NeuDepth.raised : NeuDepth.inset,
      highlighted: selected,
      accentColor: primaryColor,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      borderRadius: AppRadius.wellRadius,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _FramePreviewThumb(
            svgPath: highestAutoFrame.svgPath,
            glowColor: primaryColor,
            isUnlocked: true,
            showAutoBadge: true,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.profileFrameAutoLabel,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                ProfileUiHelpers.frameLabel(context, highestAutoFrame.id),
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FrameOptionChip extends StatelessWidget {
  final AvatarFrameSpec frame;
  final bool unlocked;
  final bool selected;
  final String requirementLabel;
  final ({int current, int target, double progress}) progressData;
  final VoidCallback onTap;

  const _FrameOptionChip({
    required this.frame,
    required this.unlocked,
    required this.selected,
    required this.requirementLabel,
    required this.progressData,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final rarityColor = ProfileUiHelpers.rarityColor(frame.rarity);

    return NeuSurface(
      depth: selected ? NeuDepth.raised : NeuDepth.inset,
      highlighted: selected,
      accentColor: frame.glowColor,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      borderRadius: AppRadius.wellRadius,
      child: Opacity(
        opacity: unlocked ? 1.0 : 0.62,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _FramePreviewThumb(
              svgPath: frame.svgPath,
              glowColor: frame.glowColor,
              isUnlocked: unlocked,
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 165),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          ProfileUiHelpers.frameLabel(context, frame.id),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: rarityColor,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    requirementLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (!unlocked && progressData.target > 1) ...[
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 110,
                      child: NeumorphicProgressBar(
                        value: progressData.progress,
                        height: 4,
                        accentColor: rarityColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FramePreviewThumb extends StatelessWidget {
  final String svgPath;
  final Color glowColor;
  final bool isUnlocked;
  final bool showAutoBadge;

  const _FramePreviewThumb({
    required this.svgPath,
    required this.glowColor,
    required this.isUnlocked,
    this.showAutoBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SizedBox(
      width: 34,
      height: 34,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 23,
            height: 23,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark
                  ? const Color(0xFF1F242D)
                  : ThemeUtils.debossedSurfaceColor(theme.cardColor, isDark),
            ),
          ),
          SvgPicture.asset(svgPath, width: 34, height: 34),
          if (!isUnlocked)
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.55),
              ),
              child: const Icon(
                Icons.lock_rounded,
                size: 11,
                color: Colors.white,
              ),
            )
          else if (showAutoBadge)
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: Container(
                width: 13,
                height: 13,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: glowColor,
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  size: 8.5,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
