import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/badge_entity.dart';
import 'profile_ui_helpers.dart';

class BadgesSectionCard extends StatelessWidget {
  final List<BadgeEntity> badges;

  const BadgesSectionCard({super.key, required this.badges});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = S.of(context);
    final unlockedCount = badges.where((b) => b.isUnlocked).length;

    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgSectionHeader(
            svgPath: 'assets/svg/badges/badge_xp_master.svg',
            accentColor: const Color(0xFFA855F7),
            title: l10n.profileBadgesTitle,
            trailing: NeuChip(
              label: l10n.profileBadgesUnlockedCount(
                unlockedCount,
                badges.length,
              ),
              color: const Color(0xFFA855F7),
            ),
          ),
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
                children: badges.map((badge) {
                  return SizedBox(
                    width: itemWidth,
                    child: _BadgeTile(
                      badge: badge,
                      onTap: () => _showBadgeDetails(context, badge),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          if (badges.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  l10n.badgeLockedStatus,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showBadgeDetails(BuildContext context, BadgeEntity badge) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final meta = ProfileUiHelpers.badgeMeta(context, badge.id);
    final rarityColor = ProfileUiHelpers.rarityColor(badge.rarity);
    final rarityLabel = ProfileUiHelpers.rarityLabel(context, badge.rarity);

    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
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
                        ? const Color(0xFF10B981)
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
    );
  }

  String _formatUnlockedDate(BuildContext context, DateTime date) {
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      borderRadius: AppRadius.wellRadius,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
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
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: badge.isUnlocked
                        ? rarityColor
                        : colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                ),
              ),
              if (badge.isUnlocked)
                SvgPicture.asset(
                  'assets/svg/badges/badge_perfect_day.svg',
                  width: 16,
                  height: 16,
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
          const SizedBox(height: 10),
          SvgBadgeEmblem(
            svgPath: meta.svgPath,
            accentColor: rarityColor,
            size: 60,
            isUnlocked: badge.isUnlocked,
            progress: badge.progress,
            showProgressRing: true,
          ),
          const SizedBox(height: 10),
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
