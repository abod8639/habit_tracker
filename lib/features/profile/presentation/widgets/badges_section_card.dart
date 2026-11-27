import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_pill_toggle.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../data/datasources/profile_score_calculator.dart';
import '../../domain/entities/badge_entity.dart';
import '../../domain/entities/profile_customization.dart';
import '../helpers/profile_customization_visuals.dart';
import 'profile_ui_helpers.dart';

class BadgesSectionCard extends StatefulWidget {
  final List<BadgeEntity> badges;
  final bool showAll;

  const BadgesSectionCard({
    super.key,
    required this.badges,
    this.showAll = false,
  });

  /// Opens a draggable bottom sheet displaying the full filterable badges grid.
  static Future<void> showAllSheet(
    BuildContext context,
    List<BadgeEntity> badges,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (sheetContext) => DraggableScrollableSheet(
        initialChildSize: 0.78,
        minChildSize: 0.45,
        maxChildSize: 0.94,
        expand: false,
        builder: (_, scrollController) => Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.dialog),
            ),
            border: Border(
              top: BorderSide(
                color: ThemeUtils.subtleBorderColor(isDark),
                width: 1.2,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.pillRadius,
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.35,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    child: BadgesSectionCard(
                      badges: badges,
                      showAll: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Opens the detailed Neumorphic modal for a single [badge].
  static void showBadgeDetails(BuildContext context, BadgeEntity badge) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final meta = ProfileUiHelpers.badgeMeta(context, badge.id);
    final rarityColor = ProfileUiHelpers.rarityColor(badge.rarity);
    final rarityLabel = ProfileUiHelpers.rarityLabel(context, badge.rarity);
    final rewardXp = ProfileScoreCalculator.badgeRewardXp(badge.rarity);
    final unlockedFrame = ProfileCustomization.frameUnlockedByBadge(badge.id);

    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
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
              color: badge.isUnlocked
                  ? rarityColor.withValues(alpha: isDark ? 0.50 : 0.35)
                  : ThemeUtils.subtleBorderColor(isDark),
              width: 1.4,
            ),
            boxShadow: AppShadows.softCard(isDark: isDark),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
              SvgBadgeEmblem(
                svgPath: meta.svgPath,
                accentColor: rarityColor,
                size: 96,
                isUnlocked: badge.isUnlocked,
                progress: badge.progress,
                showProgressRing: !badge.isUnlocked,
              ),
              const SizedBox(height: 16),
              Text(
                meta.title,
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
                  SvgNeuPill(
                    label: badge.isUnlocked
                        ? l10n.badgeUnlockedStatus
                        : l10n.badgeLockedStatus,
                    svgPath: badge.isUnlocked
                        ? 'assets/svg/badges/badge_perfect_day.svg'
                        : ProfileUiHelpers.lockSvg,
                    color: badge.isUnlocked
                        ? dialogContext.appColors.success
                        : theme.colorScheme.onSurfaceVariant,
                    iconSize: 14,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                meta.description,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.badgeProgressLabel(
                      badge.currentValue,
                      badge.targetValue,
                    ),
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: rarityColor,
                    ),
                  ),
                  Text(
                    '${(badge.progress * 100).round()}%',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: rarityColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              NeumorphicProgressBar(
                value: badge.progress,
                height: 8,
                accentColor: rarityColor,
              ),
              const SizedBox(height: 12),
              NeuSurface(
                depth: NeuDepth.inset,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                borderRadius: AppRadius.wellRadius,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.badgeRewardTitle,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: [
                        SvgNeuPill(
                          label: l10n.questRewardXpLabel(rewardXp),
                          svgPath: ProfileUiHelpers.lightningSvg,
                          color: dialogContext.appColors.warning,
                          iconSize: 13,
                        ),
                        if (unlockedFrame != null)
                          SvgNeuPill(
                            label: l10n.badgeRewardFrameLabel(
                              ProfileUiHelpers.frameLabel(
                                context,
                                unlockedFrame.id,
                              ),
                            ),
                            svgPath: unlockedFrame.svgPath,
                            color: ProfileCustomizationVisuals.frameGlowColor(
                              unlockedFrame.id,
                            ),
                            iconSize: 15,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (badge.isUnlocked && badge.unlockedAt != null) ...[
                const SizedBox(height: 12),
                Text(
                  _formatUnlockedDate(context, badge.unlockedAt!),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(
                  MaterialLocalizations.of(dialogContext).closeButtonLabel,
                ),
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }

  static String _formatUnlockedDate(BuildContext context, DateTime date) {
    final localizations = Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    );
    if (localizations != null) {
      return localizations.formatMediumDate(date);
    }
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  /// Orders unlocked badges first (highest rarity first), followed by
  /// closest-to-unlock locked badges (highest progress first).
  static List<BadgeEntity> sortForDisplay(List<BadgeEntity> badges) {
    final indexed = badges.asMap().entries.toList();
    indexed.sort((a, b) {
      final badgeA = a.value;
      final badgeB = b.value;
      if (badgeA.isUnlocked != badgeB.isUnlocked) {
        return badgeA.isUnlocked ? -1 : 1;
      }
      if (badgeA.isUnlocked) {
        final rarityCmp = badgeB.rarity.index.compareTo(badgeA.rarity.index);
        if (rarityCmp != 0) return rarityCmp;
      } else {
        final progressCmp = badgeB.progress.compareTo(badgeA.progress);
        if (progressCmp != 0) return progressCmp;
        final rarityCmp = badgeA.rarity.index.compareTo(badgeB.rarity.index);
        if (rarityCmp != 0) return rarityCmp;
      }
      return a.key.compareTo(b.key);
    });
    return indexed.map((entry) => entry.value).toList();
  }

  @override
  State<BadgesSectionCard> createState() => _BadgesSectionCardState();
}

class _BadgesSectionCardState extends State<BadgesSectionCard> {
  static const int _previewLimit = 10;
  static const Color _accentColor = AppColors.epicPurple;

  int _filterIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = S.of(context);
    final sortedBadges = BadgesSectionCard.sortForDisplay(widget.badges);
    final unlockedCount = widget.badges.where((b) => b.isUnlocked).length;
    final double overallProgress = widget.badges.isEmpty
        ? 0.0
        : (unlockedCount / widget.badges.length).clamp(0.0, 1.0);

    if (!widget.showAll) {
      return _buildCompactCard(
        context,
        theme: theme,
        l10n: l10n,
        sortedBadges: sortedBadges,
        unlockedCount: unlockedCount,
        overallProgress: overallProgress,
      );
    }

    return _buildExpandedCard(
      context,
      theme: theme,
      l10n: l10n,
      sortedBadges: sortedBadges,
      unlockedCount: unlockedCount,
      overallProgress: overallProgress,
    );
  }

  Widget _buildCompactCard(
    BuildContext context, {
    required ThemeData theme,
    required S l10n,
    required List<BadgeEntity> sortedBadges,
    required int unlockedCount,
    required double overallProgress,
  }) {
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final previewBadges = sortedBadges.take(_previewLimit).toList();
    final int remainingCount = sortedBadges.length - previewBadges.length;

    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: ThemeUtils.softGradient(
                    baseColor: theme.cardColor,
                    isDark: isDark,
                  ),
                  border: Border.all(
                    color: _accentColor.withValues(alpha: isDark ? 0.45 : 0.35),
                    width: 1.2,
                  ),
                  boxShadow: AppShadows.dotIndicator(isDark: isDark),
                ),
                child: SvgPicture.asset('assets/svg/badges/badge_xp_master.svg'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.profileBadgesTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.profileBadgesUnlockedCount(
                        unlockedCount,
                        widget.badges.length,
                      ),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.badges.isNotEmpty)
                TextButton(
                  onPressed: () =>
                      BadgesSectionCard.showAllSheet(context, widget.badges),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    l10n.streakViewAll,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: NeumorphicProgressBar(
                  value: overallProgress,
                  height: 6,
                  accentColor: _accentColor,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${(overallProgress * 100).round()}%',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: _accentColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (widget.badges.isEmpty)
            _buildEmptyState(theme, l10n.badgeLockedStatus)
          else
            SizedBox(
              height:
                  170 *
                  MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.35),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 4),
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount:
                    previewBadges.length + (remainingCount > 0 ? 1 : 0),
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  if (index < previewBadges.length) {
                    final badge = previewBadges[index];
                    return SizedBox(
                      width: 128,
                      child: _BadgeTile(
                        badge: badge,
                        onTap: () =>
                            BadgesSectionCard.showBadgeDetails(context, badge),
                      ),
                    );
                  }
                  return SizedBox(
                    width: 112,
                    child: _MoreBadgesTile(
                      remainingCount: remainingCount,
                      onTap: () =>
                          BadgesSectionCard.showAllSheet(context, widget.badges),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildExpandedCard(
    BuildContext context, {
    required ThemeData theme,
    required S l10n,
    required List<BadgeEntity> sortedBadges,
    required int unlockedCount,
    required double overallProgress,
  }) {
    final List<BadgeEntity> filteredBadges;
    switch (_filterIndex) {
      case 1:
        filteredBadges = sortedBadges.where((b) => b.isUnlocked).toList();
        break;
      case 2:
        filteredBadges = sortedBadges.where((b) => !b.isUnlocked).toList();
        break;
      default:
        filteredBadges = sortedBadges;
    }

    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgSectionHeader(
            svgPath: 'assets/svg/badges/badge_xp_master.svg',
            accentColor: _accentColor,
            title: l10n.profileBadgesTitle,
            trailing: NeuChip(
              label: l10n.profileBadgesUnlockedCount(
                unlockedCount,
                widget.badges.length,
              ),
              color: _accentColor,
            ),
          ),
          NeumorphicProgressBar(
            value: overallProgress,
            height: 6,
            accentColor: _accentColor,
          ),
          const SizedBox(height: 14),
          NeumorphicPillToggle(
            isExpanded: true,
            height: 36,
            activeColor: _accentColor,
            options: [
              l10n.badgesFilterAll,
              l10n.badgeUnlockedStatus,
              l10n.badgeLockedStatus,
            ],
            selectedIndex: _filterIndex,
            onSelect: (index) => setState(() => _filterIndex = index),
          ),
          const SizedBox(height: 16),
          if (filteredBadges.isEmpty)
            _buildEmptyState(
              theme,
              _filterIndex == 1
                  ? l10n.badgesEmptyUnlocked
                  : (_filterIndex == 2
                        ? l10n.badgesEmptyLocked
                        : l10n.badgeLockedStatus),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final int crossAxisCount = constraints.maxWidth >= 560 ? 3 : 2;
                const double spacing = 12;
                final double itemWidth =
                    (constraints.maxWidth - (spacing * (crossAxisCount - 1))) /
                    crossAxisCount;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: filteredBadges.map((badge) {
                    return SizedBox(
                      width: itemWidth,
                      child: _BadgeTile(
                        badge: badge,
                        onTap: () =>
                            BadgesSectionCard.showBadgeDetails(context, badge),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _MoreBadgesTile extends StatelessWidget {
  final int remainingCount;
  final VoidCallback onTap;

  const _MoreBadgesTile({
    required this.remainingCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = S.of(context);
    const Color accentColor = AppColors.epicPurple;

    return NeuSurface(
      depth: NeuDepth.raised,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      borderRadius: AppRadius.wellRadius,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const NeuOrb(
            size: 46,
            icon: Icons.grid_view_rounded,
            color: accentColor,
          ),
          const SizedBox(height: 10),
          Text(
            l10n.badgesMoreCount(remainingCount),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.streakViewAll,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final BadgeEntity badge;
  final VoidCallback onTap;

  const _BadgeTile({required this.badge, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final meta = ProfileUiHelpers.badgeMeta(context, badge.id);
    final rarityColor = ProfileUiHelpers.rarityColor(badge.rarity);

    return NeuSurface(
      depth: badge.isUnlocked ? NeuDepth.raised : NeuDepth.inset,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
      borderRadius: AppRadius.wellRadius,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.badgeRadius,
                    color: rarityColor.withValues(
                      alpha: badge.isUnlocked ? (isDark ? 0.20 : 0.12) : 0.07,
                    ),
                    border: Border.all(
                      color: rarityColor.withValues(
                        alpha: badge.isUnlocked ? 0.45 : 0.18,
                      ),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    ProfileUiHelpers.rarityLabel(context, badge.rarity),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: badge.isUnlocked
                          ? rarityColor
                          : colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              if (badge.isUnlocked)
                SvgPicture.asset(
                  'assets/svg/badges/badge_perfect_day.svg',
                  width: 15,
                  height: 15,
                )
              else
                Text(
                  '${badge.currentValue}/${badge.targetValue}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SvgBadgeEmblem(
            svgPath: meta.svgPath,
            accentColor: rarityColor,
            size: 56,
            isUnlocked: badge.isUnlocked,
            progress: badge.progress,
            showProgressRing: true,
          ),
          const SizedBox(height: 8),
          Text(
            meta.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: badge.isUnlocked
                  ? colorScheme.onSurface
                  : colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          NeumorphicProgressBar(
            value: badge.progress,
            height: 5,
            accentColor: badge.isUnlocked
                ? rarityColor
                : colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
          ),
        ],
      ),
    );
  }
}
