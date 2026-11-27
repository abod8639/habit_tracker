import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/badge_entity.dart';
import '../profile_ui_helpers.dart';

/// Compact horizontal strip for selecting up to 3 pinned showcase badges,
/// with a "View all" modal sheet when many badges are unlocked.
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
    final l10n = S.of(context);
    final sorted = _sortedBadges();
    final textScale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.35);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.profilePinnedBadgesTitle(pinnedIds.length),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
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
        const SizedBox(height: 2),
        Text(
          l10n.profilePinBadgeHint,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        if (sorted.isEmpty)
          Text(
            l10n.badgeLockedStatus,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          )
        else
          SizedBox(
            height: 44 * textScale,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 2),
              itemCount: sorted.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final badge = sorted[index];
                return _PinnedBadgeChip(
                  badge: badge,
                  isPinned: pinnedIds.contains(badge.id),
                  onTap: () => onToggleBadge(badge.id),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _PinnedBadgeChip extends StatelessWidget {
  final BadgeEntity badge;
  final bool isPinned;
  final VoidCallback onTap;

  const _PinnedBadgeChip({
    required this.badge,
    required this.isPinned,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final meta = ProfileUiHelpers.badgeMeta(context, badge.id);
    final rarityColor = ProfileUiHelpers.rarityColor(badge.rarity);

    return NeuSurface(
      depth: isPinned ? NeuDepth.raised : NeuDepth.inset,
      highlighted: isPinned,
      accentColor: rarityColor,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      borderRadius: AppRadius.pillRadius,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(meta.svgPath, width: 18, height: 18),
          const SizedBox(width: 6),
          Text(
            meta.title,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: isPinned ? rarityColor : colorScheme.onSurface,
            ),
          ),
          if (isPinned) ...[
            const SizedBox(width: 4),
            Icon(Icons.push_pin_rounded, size: 13, color: rarityColor),
          ],
        ],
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

    return DraggableScrollableSheet(
      initialChildSize: 0.62,
      minChildSize: 0.40,
      maxChildSize: 0.88,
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
                child: SingleChildScrollView(
                  controller: controller,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.unlockedBadges.map((badge) {
                      return _PinnedBadgeChip(
                        badge: badge,
                        isPinned: _localPinned.contains(badge.id),
                        onTap: () => _handleTap(badge.id),
                      );
                    }).toList(),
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
