import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/badge_entity.dart';
import '../profile_ui_helpers.dart';

/// Displays selectable unlocked badges for the up-to-3 pinned showcase slots.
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = S.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.profilePinnedBadgesTitle(pinnedIds.length),
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.profilePinBadgeHint,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        if (unlockedBadges.isEmpty)
          Text(
            l10n.badgeLockedStatus,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: unlockedBadges.map((badge) {
              final isPinned = pinnedIds.contains(badge.id);
              final meta = ProfileUiHelpers.badgeMeta(context, badge.id);
              final rarityColor = ProfileUiHelpers.rarityColor(badge.rarity);

              return NeuSurface(
                depth: isPinned ? NeuDepth.raised : NeuDepth.inset,
                highlighted: isPinned,
                accentColor: rarityColor,
                onTap: () => onToggleBadge(badge.id),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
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
                        color: isPinned
                            ? rarityColor
                            : colorScheme.onSurface,
                      ),
                    ),
                    if (isPinned) ...[
                      const SizedBox(width: 4),
                      Icon(
                        Icons.push_pin_rounded,
                        size: 13,
                        color: rarityColor,
                      ),
                    ],
                  ],
                ),
              );
            }).toList(),
          ),
      ],
    );
  }
}
