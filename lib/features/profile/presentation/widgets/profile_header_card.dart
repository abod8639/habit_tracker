import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/badge_entity.dart';
import '../../domain/entities/profile_customization.dart';
import '../../domain/entities/user_profile_entity.dart';
import 'badges_section_card.dart';
import 'dialogs/profile_metric_details_dialog.dart';
import 'profile_ui_helpers.dart';

/// Compact Neumorphic hero card displaying user identity, XP level progress,
/// pinned showcase badges, and key quick-navigation metric wells.
class ProfileHeaderCard extends StatelessWidget {
  final UserProfileEntity profile;
  final VoidCallback? onEditNameTap;
  final VoidCallback? onCustomizeTap;
  final VoidCallback? onShareTap;

  const ProfileHeaderCard({
    super.key,
    required this.profile,
    this.onEditNameTap,
    this.onCustomizeTap,
    this.onShareTap,
  });

  BadgeEntity? _findBadge(String id) {
    for (final badge in profile.badges) {
      if (badge.id == id) return badge;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final leagueMeta = ProfileUiHelpers.leagueMeta(context, profile.league);
    final titleMeta = ProfileUiHelpers.titleMeta(
      context,
      profile.equippedTitleId,
    );
    final int levelPct = (profile.levelProgress * 100).round();

    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FramedProfileAvatar(
                displayName: profile.displayName,
                photoUrl: profile.photoUrl,
                level: profile.level,
                equippedFrameId: profile.equippedFrameId,
                league: profile.league,
                size: 74,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: onEditNameTap,
                            borderRadius: AppRadius.wellRadius,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      profile.displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: colorScheme.onSurface,
                                          ),
                                    ),
                                  ),
                                  if (onEditNameTap != null) ...[
                                    const SizedBox(width: 8),
                                    Tooltip(
                                      message: l10n.profileEditNameTooltip,
                                      child: Semantics(
                                        button: true,
                                        label: l10n.profileEditNameTooltip,
                                        child: Container(
                                          width: 32,
                                          height: 32,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: colorScheme.primary
                                                .withValues(
                                                  alpha: isDark ? 0.18 : 0.10,
                                                ),
                                            border: Border.all(
                                              color: colorScheme.primary
                                                  .withValues(alpha: 0.30),
                                              width: 0.8,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.edit_rounded,
                                            size: 15,
                                            color: colorScheme.primary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (onShareTap != null)
                          Tooltip(
                            message: l10n.profileShareCardTooltip,
                            child: IconButton(
                              onPressed: onShareTap,
                              icon: Icon(
                                Icons.share_rounded,
                                size: 20,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (profile.bio != null && profile.bio!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        profile.bio!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        SvgNeuPill(
                          label: titleMeta.title,
                          svgPath: titleMeta.svgPath,
                          color: titleMeta.color,
                        ),
                        SvgNeuPill(
                          label: leagueMeta.title,
                          svgPath: leagueMeta.svgPath,
                          color: leagueMeta.color,
                        ),
                        if (profile.cheerCount > 0)
                          NeuChip(
                            label: l10n.cheersCountLabel(profile.cheerCount),
                            icon: Icons.local_fire_department_rounded,
                            color: const Color(0xFFFF6D00),
                          ),
                        if (profile.isGuest)
                          NeuChip(
                            label: l10n.profileGuestMode,
                            icon: Icons.person_outline_rounded,
                            color: colorScheme.secondary,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Friend Code & Customize Identity Row with tactile press feedback
          if (onCustomizeTap != null || !profile.isGuest) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (onCustomizeTap != null)
                  _HeaderActionChip(
                    label: l10n.profileCustomizeButton,
                    icon: Icons.auto_awesome_rounded,
                    color: colorScheme.primary,
                    depth: NeuDepth.raised,
                    onTap: onCustomizeTap!,
                  ),
                if (!profile.isGuest && profile.friendCode != null)
                  _HeaderActionChip(
                    label: l10n.profileFriendCodeLabel(profile.friendCode!),
                    icon: Icons.copy_rounded,
                    color: const Color(0xFF06B6D4),
                    depth: NeuDepth.inset,
                    onTap: () {
                      Clipboard.setData(
                        ClipboardData(text: profile.friendCode!),
                      );
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.profileFriendCodeCopied),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
              ],
            ),
          ],
          const SizedBox(height: 14),

          // XP Level Progress Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  '${l10n.profileLevelLabel(profile.level)} • $levelPct%',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n.profileXpProgress(
                    profile.xpIntoCurrentLevel,
                    profile.xpNeededForNextLevel,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          NeumorphicProgressBar(
            value: profile.levelProgress,
            height: 10,
            accentColor: colorScheme.primary,
          ),

          // Showcase Pinned Badges (3 slots)
          const SizedBox(height: 14),
          _PinnedBadgesShowcase(
            pinnedBadgeIds: profile.pinnedBadgeIds,
            onTapCustomize: onCustomizeTap,
            onTapBadge: (badgeId) {
              final badge = _findBadge(badgeId);
              if (badge != null) {
                BadgesSectionCard.showBadgeDetails(context, badge);
              } else {
                onCustomizeTap?.call();
              }
            },
          ),
          const SizedBox(height: 14),

          // 4 Key Quick Metric Wells (non-redundant with sections below)
          Row(
            children: [
              Expanded(
                child: _ProfileMetricWell(
                  svgPath: 'assets/svg/badges/badge_xp_master.svg',
                  accentColor: const Color(0xFFF59E0B),
                  label: l10n.profileTotalXp,
                  value: '${profile.totalXp}',
                  onTap: () => ProfileMetricDetailsDialog.showXpDetails(
                    context,
                    profile: profile,
                    leagueMeta: leagueMeta,
                    levelPct: levelPct,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ProfileMetricWell(
                  svgPath: ProfileUiHelpers.lightningSvg,
                  accentColor: colorScheme.primary,
                  label: l10n.profileWeeklyXp,
                  value: '${profile.weeklyXp}',
                  onTap: () => context.push(AppRoutes.leaderboard),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _ProfileMetricWell(
                  svgPath: ProfileUiHelpers.trophySvg,
                  accentColor: const Color(0xFF06B6D4),
                  label: l10n.profileRank,
                  value: profile.weeklyRank != null
                      ? '#${profile.weeklyRank}'
                      : '-',
                  onTap: () => context.push(AppRoutes.leaderboard),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ProfileMetricWell(
                  svgPath: ProfileUiHelpers.flameSvg,
                  accentColor: const Color(0xFFFF9800),
                  label: l10n.profileCurrentStreak,
                  value: l10n.streakDay(profile.currentStreak),
                  onTap: () => context.push(AppRoutes.streak),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderActionChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final NeuDepth depth;
  final VoidCallback onTap;

  const _HeaderActionChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.depth,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: NeuSurface(
        depth: depth,
        borderRadius: AppRadius.pillRadius,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinnedBadgesShowcase extends StatelessWidget {
  final List<String> pinnedBadgeIds;
  final VoidCallback? onTapCustomize;
  final ValueChanged<String>? onTapBadge;

  const _PinnedBadgesShowcase({
    required this.pinnedBadgeIds,
    this.onTapCustomize,
    this.onTapBadge,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = S.of(context);

    return NeuSurface(
      depth: NeuDepth.inset,
      onTap: onTapCustomize,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      borderRadius: AppRadius.wellRadius,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.profilePinnedBadgesTitle(pinnedBadgeIds.length),
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  l10n.profilePinBadgeHint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(ProfileCustomization.maxPinnedBadges, (i) {
              final hasBadge = i < pinnedBadgeIds.length;
              if (!hasBadge) {
                return Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.25,
                        ),
                      ),
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.55,
                      ),
                    ),
                  ),
                );
              }
              final badgeId = pinnedBadgeIds[i];
              final meta = ProfileUiHelpers.badgeMeta(context, badgeId);
              return Padding(
                padding: const EdgeInsetsDirectional.only(start: 6),
                child: Tooltip(
                  message: meta.title,
                  child: GestureDetector(
                    onTap: onTapBadge != null
                        ? () => onTapBadge!(badgeId)
                        : onTapCustomize,
                    child: Container(
                      width: 34,
                      height: 34,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.colorScheme.primary.withValues(
                          alpha: 0.12,
                        ),
                        border: Border.all(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.40,
                          ),
                        ),
                      ),
                      child: SvgPicture.asset(meta.svgPath),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _ProfileMetricWell extends StatelessWidget {
  final String svgPath;
  final Color accentColor;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _ProfileMetricWell({
    required this.svgPath,
    required this.accentColor,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return NeuSurface(
      depth: NeuDepth.inset,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      borderRadius: AppRadius.wellRadius,
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: accentColor.withValues(alpha: 0.14),
            ),
            child: SvgPicture.asset(svgPath),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
            size: 16,
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
          ),
        ],
      ),
    );
  }
}
