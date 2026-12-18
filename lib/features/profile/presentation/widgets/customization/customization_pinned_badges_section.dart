import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/badge_entity.dart';
import '../profile_ui_helpers.dart';

/// Trophy medallion showcase strip for selecting up to 3 pinned showcase
/// badges inside a Neumorphic card, with a 2-column "View all" trophy grid.
class CustomizationPinnedBadgesSection extends StatelessWidget {
  final List<BadgeEntity> unlockedBadges;
  final List<String> pinnedIds;
  final ValueChanged<String> onToggleBadge;

  const CustomizationPinnedBadgesSection({
    super.key,
    required this.unlockedBadges,
    required this.pinnedIds,
    required this.onToggleBadge,
  });

  List<BadgeEntity> _sortedBadges() {
    final pinned = <BadgeEntity>[];
    final rest = <BadgeEntity>[];
    for (final badge in unlockedBadges) {
      if (pinnedIds.contains(badge.id)) {
        pinned.add(badge);
      } else {
        rest.add(badge);
      }
    }
    rest.sort((a, b) => b.rarity.index.compareTo(a.rarity.index));
    return [...pinned, ...rest];
  }

  void _openAllBadgesSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => _PinnedBadgesPickerSheet(
        unlockedBadges: unlockedBadges,
        initialPinnedIds: pinnedIds,
        onToggleBadge: onToggleBadge,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final appColors = context.appColors;
    final l10n = S.of(context);
    final sorted = _sortedBadges();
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
                        color: appColors.warning.withValues(alpha: 0.16),
                      ),
                      child: Icon(
                        Icons.workspace_premium_rounded,
                        size: 16,
                        color: appColors.warning,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        l10n.profilePinnedBadgesTitle(pinnedIds.length),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (unlockedBadges.isNotEmpty)
                TextButton(
                  onPressed: () => _openAllBadgesSheet(context),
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
          const SizedBox(height: 4),
          Text(
            l10n.profilePinBadgeHint,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          if (sorted.isEmpty)
            NeuSurface(
              depth: NeuDepth.inset,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              borderRadius: AppRadius.wellRadius,
              child: Row(
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 18,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.badgeLockedStatus,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              height: 120 * textScale,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                itemCount: sorted.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final badge = sorted[index];
                  return SizedBox(
                    width: 114,
                    child: _PinnedBadgeTrophyCard(
                      badge: badge,
                      isPinned: pinnedIds.contains(badge.id),
                      onTap: () => onToggleBadge(badge.id),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _PinnedBadgeTrophyCard extends StatelessWidget {
  final BadgeEntity badge;
  final bool isPinned;
  final VoidCallback onTap;

  const _PinnedBadgeTrophyCard({
    required this.badge,
    required this.isPinned,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final meta = ProfileUiHelpers.badgeMeta(context, badge.id);
    final rarityColor = ProfileUiHelpers.rarityColor(badge.rarity);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
        decoration: BoxDecoration(
          borderRadius: AppRadius.wellRadius,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(
                rarityColor.withValues(
                  alpha: isPinned
                      ? (isDark ? 0.22 : 0.11)
                      : (isDark ? 0.08 : 0.04),
                ),
                theme.cardColor,
              ),
              theme.cardColor,
            ],
          ),
          border: Border.all(
            color: isPinned
                ? rarityColor.withValues(alpha: isDark ? 0.85 : 0.72)
                : rarityColor.withValues(alpha: isDark ? 0.30 : 0.20),
            width: isPinned ? 1.8 : 1.0,
          ),
          boxShadow: [
            ...AppShadows.softCard(isDark: isDark),
            if (isPinned)
              ...AppShadows.bloom(
                color: rarityColor,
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
                        alpha: isDark ? 0.20 : 0.12,
                      ),
                    ),
                    child: Text(
                      ProfileUiHelpers.rarityLabel(context, badge.rarity),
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
                Icon(
                  isPinned
                      ? Icons.push_pin_rounded
                      : Icons.push_pin_outlined,
                  size: 14,
                  color: isPinned
                      ? rarityColor
                      : colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                ),
              ],
            ),
            SvgBadgeEmblem(
              svgPath: meta.svgPath,
              accentColor: rarityColor,
              size: 46,
              isUnlocked: true,
            ),
            Text(
              meta.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10.5,
                height: 1.15,
                fontWeight: FontWeight.bold,
                color: isPinned ? rarityColor : colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinnedBadgesPickerSheet extends StatefulWidget {
  final List<BadgeEntity> unlockedBadges;
  final List<String> initialPinnedIds;
  final ValueChanged<String> onToggleBadge;

  const _PinnedBadgesPickerSheet({
    required this.unlockedBadges,
    required this.initialPinnedIds,
    required this.onToggleBadge,
  });

  @override
  State<_PinnedBadgesPickerSheet> createState() =>
      _PinnedBadgesPickerSheetState();
}

class _PinnedBadgesPickerSheetState extends State<_PinnedBadgesPickerSheet> {
  late List<String> _localPinned;

  @override
  void initState() {
    super.initState();
    _localPinned = List<String>.from(widget.initialPinnedIds);
  }

  void _handleTap(String badgeId) {
    widget.onToggleBadge(badgeId);
    setState(() {
      if (_localPinned.contains(badgeId)) {
        _localPinned.remove(badgeId);
      } else if (_localPinned.length < 3) {
        _localPinned.add(badgeId);
      } else {
        _localPinned.removeAt(0);
        _localPinned.add(badgeId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final textScale = MediaQuery.textScalerOf(
      context,
    ).scale(1.0).clamp(1.0, 1.35);

    final sorted = List<BadgeEntity>.from(widget.unlockedBadges)
      ..sort((a, b) => b.rarity.index.compareTo(a.rarity.index));

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.90,
      expand: false,
      builder: (_, controller) => Container(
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
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.profilePinnedBadgesTitle(_localPinned.length),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            l10n.profilePinBadgeHint,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  controller: controller,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 136 * textScale,
                  ),
                  itemCount: sorted.length,
                  itemBuilder: (context, index) {
                    final badge = sorted[index];
                    return _PinnedBadgeTrophyCard(
                      badge: badge,
                      isPinned: _localPinned.contains(badge.id),
                      onTap: () => _handleTap(badge.id),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
