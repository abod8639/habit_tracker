import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_pill_toggle.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/profile_customization.dart';
import '../../../domain/entities/user_profile_entity.dart';
import '../../helpers/profile_customization_visuals.dart';
import '../profile_ui_helpers.dart';
import 'frames_treasure_gallery_sheet.dart';

/// Filterable horizontal showcase carousel for avatar frames inside a
/// Neumorphic card, paired with a full-scale "View all" Treasure Vault sheet.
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

  List<AvatarFrameSpec> _filteredAndSortedFrames() {
    final unlocked = <AvatarFrameSpec>[];
    final locked = <AvatarFrameSpec>[];
    for (final frame in ProfileCustomization.avatarFrames) {
      if (filterIndex == 1 && frame.isAchievementFrame) continue;
      if (filterIndex == 2 && !frame.isAchievementFrame) continue;
      if (ProfileCustomization.isFrameUnlockedForProfile(frame.id, profile)) {
        if (frame.id == selectedFrameId) {
          unlocked.insert(0, frame);
        } else {
          unlocked.add(frame);
        }
      } else {
        locked.add(frame);
      }
    }
    return [...unlocked, ...locked];
  }

  void _openAllFramesSheet(BuildContext context) {
    FramesTreasureGallerySheet.show(
      context,
      profile: profile,
      initialSelectedId: selectedFrameId,
      initialFilterIndex: filterIndex,
      onSelectFrame: onSelectFrame,
      onLockedTap: onLockedTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = S.of(context);
    final highestAutoFrame = ProfileCustomization.highestUnlockedFrameForProfile(
      profile,
    );
    final frames = _filteredAndSortedFrames();
    final showAutoChip = filterIndex == 0;
    final totalCount = frames.length + (showAutoChip ? 1 : 0);
    final unlockedCount = ProfileCustomization.avatarFrames
        .where((f) => ProfileCustomization.isFrameUnlockedForProfile(f.id, profile))
        .length;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.35);

    return SoftCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colorScheme.primary.withValues(alpha: 0.14),
                      ),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        size: 15,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        l10n.profileFramesSection,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    NeuChip(
                      label:
                          '$unlockedCount/${ProfileCustomization.avatarFrames.length}',
                      color: colorScheme.primary,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _openAllFramesSheet(context),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  l10n.streakViewAll,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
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
          const SizedBox(height: 12),
          SizedBox(
            height: 168 * textScale,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              itemCount: totalCount,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                if (showAutoChip && index == 0) {
                  return _AutoFrameCard(
                    profile: profile,
                    highestAutoFrame: highestAutoFrame,
                    selected: selectedFrameId == null,
                    primaryColor: colorScheme.primary,
                    onTap: () => onSelectFrame(null),
                  );
                }
                final frame = frames[showAutoChip ? index - 1 : index];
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
                return _MiniTreasureFrameCard(
                  profile: profile,
                  frame: frame,
                  unlocked: unlocked,
                  selected: selectedFrameId == frame.id,
                  requirementLabel: reqLabel,
                  progressData: progressData,
                  onTap: unlocked
                      ? () => onSelectFrame(frame.id)
                      : () => onLockedTap(reqLabel),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AutoFrameCard extends StatelessWidget {
  final UserProfileEntity profile;
  final AvatarFrameSpec highestAutoFrame;
  final bool selected;
  final Color primaryColor;
  final VoidCallback onTap;

  const _AutoFrameCard({
    required this.profile,
    required this.highestAutoFrame,
    required this.selected,
    required this.primaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 124,
        padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
        decoration: BoxDecoration(
          borderRadius: AppRadius.wellRadius,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(
                primaryColor.withValues(
                  alpha: selected ? (isDark ? 0.22 : 0.12) : (isDark ? 0.10 : 0.05),
                ),
                theme.cardColor,
              ),
              theme.cardColor,
            ],
          ),
          border: Border.all(
            color: selected
                ? primaryColor.withValues(alpha: isDark ? 0.85 : 0.72)
                : primaryColor.withValues(alpha: isDark ? 0.30 : 0.20),
            width: selected ? 1.8 : 1.1,
          ),
          boxShadow: [
            ...AppShadows.softCard(isDark: isDark),
            if (selected)
              ...AppShadows.bloom(
                color: primaryColor,
                isDark: isDark,
                blur: 10,
                spread: 0.4,
              ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.pillRadius,
                    color: primaryColor.withValues(alpha: isDark ? 0.22 : 0.12),
                  ),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    size: 11,
                    color: primaryColor,
                  ),
                ),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 16,
                  color: selected
                      ? primaryColor
                      : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                ),
              ],
            ),
            SizedBox(
              width: 66,
              height: 66,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 66,
                    height: 66,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          primaryColor.withValues(alpha: isDark ? 0.32 : 0.20),
                          AppColors.transparent,
                        ],
                      ),
                    ),
                  ),
                  FramedProfileAvatar(
                    displayName: profile.displayName,
                    photoUrl: profile.photoUrl,
                    level: profile.level,
                    equippedFrameId: highestAutoFrame.id,
                    league: profile.league,
                    size: 48,
                    showLeagueCrest: false,
                  ),
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.profileFrameAutoLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: selected ? primaryColor : theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ProfileUiHelpers.frameLabel(context, highestAutoFrame.id),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniTreasureFrameCard extends StatelessWidget {
  final UserProfileEntity profile;
  final AvatarFrameSpec frame;
  final bool unlocked;
  final bool selected;
  final String requirementLabel;
  final ({int current, int target, double progress}) progressData;
  final VoidCallback onTap;

  const _MiniTreasureFrameCard({
    required this.profile,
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
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final rarityColor = ProfileUiHelpers.rarityColor(frame.rarity);
    final glowColor = ProfileCustomizationVisuals.frameGlowColor(frame.id);
    final gradientColors =
        ProfileCustomizationVisuals.frameGradientColors(frame.id);
    final secondaryColor =
        gradientColors.length > 1 ? gradientColors[1] : glowColor;

    final Color borderColor = selected
        ? glowColor.withValues(alpha: isDark ? 0.88 : 0.75)
        : unlocked
            ? rarityColor.withValues(alpha: isDark ? 0.42 : 0.28)
            : rarityColor.withValues(alpha: isDark ? 0.18 : 0.14);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 124,
        padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
        decoration: BoxDecoration(
          borderRadius: AppRadius.wellRadius,
          color: unlocked
              ? null
              : ThemeUtils.debossedSurfaceColor(theme.cardColor, isDark),
          gradient: unlocked
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.alphaBlend(
                      glowColor.withValues(
                        alpha: selected
                            ? (isDark ? 0.20 : 0.11)
                            : (isDark ? 0.10 : 0.05),
                      ),
                      theme.cardColor,
                    ),
                    theme.cardColor,
                  ],
                )
              : null,
          border: Border.all(
            color: borderColor,
            width: selected ? 1.8 : 1.1,
          ),
          boxShadow: [
            if (unlocked)
              ...AppShadows.softCard(isDark: isDark)
            else
              ...AppShadows.insetWell(isDark: isDark),
            if (selected)
              ...AppShadows.bloom(
                color: glowColor,
                isDark: isDark,
                blur: 10,
                spread: 0.4,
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
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.pillRadius,
                      color: rarityColor.withValues(
                        alpha: unlocked
                            ? (isDark ? 0.20 : 0.12)
                            : (isDark ? 0.12 : 0.07),
                      ),
                    ),
                    child: Text(
                      ProfileUiHelpers.rarityLabel(context, frame.rarity),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: rarityColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                if (selected)
                  Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: glowColor,
                  )
                else if (!unlocked)
                  Icon(
                    Icons.lock_rounded,
                    size: 13,
                    color: colorScheme.onSurfaceVariant,
                  ),
              ],
            ),
            SizedBox(
              width: 66,
              height: 66,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 66,
                    height: 66,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          glowColor.withValues(
                            alpha: unlocked
                                ? (isDark ? 0.30 : 0.18)
                                : (isDark ? 0.14 : 0.08),
                          ),
                          secondaryColor.withValues(alpha: 0.06),
                          AppColors.transparent,
                        ],
                        stops: const [0.0, 0.55, 1.0],
                      ),
                    ),
                  ),
                  Opacity(
                    opacity: unlocked ? 1.0 : 0.88,
                    child: FramedProfileAvatar(
                      displayName: profile.displayName,
                      photoUrl: profile.photoUrl,
                      level: profile.level,
                      equippedFrameId: frame.id,
                      league: profile.league,
                      size: 48,
                      showLeagueCrest: false,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  ProfileUiHelpers.frameLabel(context, frame.id),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: unlocked
                        ? colorScheme.onSurface
                        : colorScheme.onSurface.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  selected ? l10n.currentlySelected : requirementLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    color: selected ? glowColor : colorScheme.onSurfaceVariant,
                  ),
                ),
                if (!unlocked && progressData.target > 1) ...[
                  const SizedBox(height: 4),
                  NeumorphicProgressBar(
                    value: progressData.progress,
                    height: 3.5,
                    accentColor: rarityColor,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
