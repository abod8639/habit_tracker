import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:habit_tracker/core/utils/click_throttler.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/badge_entity.dart';
import '../../../domain/entities/leaderboard_entry_entity.dart';
import '../../../domain/entities/user_profile_entity.dart';
import '../badges_section_card.dart';
import '../profile_ui_helpers.dart';

/// Displays live competitive motivators in the Arena:
/// - Active streak multiplier & weekly quests completion boost
/// - Closest unlockable achievement trophy with progress bar
/// - Quick 1v1 duel challenge prompt when no active duel exists
class ArenaMotivatorsCard extends StatefulWidget {
  final UserProfileEntity profile;
  final bool hasActiveDuels;
  final LeaderboardEntryEntity? suggestedOpponent;
  final Future<bool> Function(String opponentUid, String opponentName)?
      onChallengeDuel;

  const ArenaMotivatorsCard({
    super.key,
    required this.profile,
    required this.hasActiveDuels,
    this.suggestedOpponent,
    this.onChallengeDuel,
  });

  @override
  State<ArenaMotivatorsCard> createState() => _ArenaMotivatorsCardState();
}

class _ArenaMotivatorsCardState extends State<ArenaMotivatorsCard> {
  bool _isChallenging = false;
  final ClickThrottler _throttler = ClickThrottler();

  @override
  void dispose() {
    _throttler.dispose();
    super.dispose();
  }

  BadgeEntity? _closestLockedBadge() {
    final locked = widget.profile.badges.where((b) => !b.isUnlocked).toList();
    if (locked.isEmpty) return null;
    locked.sort((a, b) {
      final progressCmp = b.progress.compareTo(a.progress);
      if (progressCmp != 0) return progressCmp;
      return a.rarity.index.compareTo(b.rarity.index);
    });
    return locked.first;
  }

  Future<void> _sendChallenge(LeaderboardEntryEntity target) async {
    final handler = widget.onChallengeDuel;
    if (handler == null || _isChallenging) return;
    await _throttler.runAsync(() async {
      if (mounted) setState(() => _isChallenging = true);
      try {
        await handler(target.uid, target.displayName);
      } finally {
        if (mounted) setState(() => _isChallenging = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final appColors = context.appColors;
    final l10n = S.of(context);

    final nextBadge = _closestLockedBadge();
    final multiplier = widget.profile.weeklyXpBreakdown.currentMultiplier;
    final doneQuests = widget.profile.weeklyQuests
        .where((q) => q.isCompleted)
        .length;
    final totalQuests = widget.profile.weeklyQuests.length;
    final showDuelPrompt =
        !widget.profile.isGuest &&
        !widget.hasActiveDuels &&
        widget.suggestedOpponent != null &&
        widget.onChallengeDuel != null;

    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgSectionHeader(
            svgPath: 'assets/svg/badges/badge_streak_7.svg',
            accentColor: AppColors.streakFlame,
            title: l10n.arenaNextGoalTitle,
            trailing: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                if (multiplier > 1.0)
                  NeuChip(
                    label: l10n.arenaStreakBoostActive(
                      multiplier.toStringAsFixed(1),
                    ),
                    icon: Icons.local_fire_department_rounded,
                    color: AppColors.streakFlame,
                  ),
                if (totalQuests > 0)
                  NeuChip(
                    label: l10n.weeklyQuestsProgress(doneQuests, totalQuests),
                    icon: Icons.task_alt_rounded,
                    color: appColors.info,
                  ),
              ],
            ),
          ),

          if (nextBadge != null) ...[
            _NextBadgeTargetTile(badge: nextBadge),
          ] else ...[
            NeuSurface(
              depth: NeuDepth.inset,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              borderRadius: AppRadius.wellRadius,
              child: Row(
                children: [
                  Icon(
                    Icons.emoji_events_rounded,
                    color: appColors.warning,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.arenaAllBadgesUnlocked,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: appColors.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (showDuelPrompt) ...[
            const SizedBox(height: 12),
            NeuSurface(
              depth: NeuDepth.inset,
              padding: const EdgeInsets.all(12),
              borderRadius: AppRadius.wellRadius,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      FramedProfileAvatar(
                        displayName: widget.suggestedOpponent!.displayName,
                        photoUrl: widget.suggestedOpponent!.photoUrl,
                        level: widget.suggestedOpponent!.level,
                        equippedFrameId:
                            widget.suggestedOpponent!.equippedFrameId,
                        league: widget.suggestedOpponent!.league,
                        size: 38,
                        showLeagueCrest: false,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.arenaDuelPromptTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.duelPink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.arenaDuelPromptDesc,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  NeumorphicButton(
                    text: l10n.arenaChallengePlayer(
                      widget.suggestedOpponent!.displayName,
                    ),
                    icon: Icons.sports_mma_rounded,
                    accentColor: AppColors.duelPink,
                    height: 38,
                    isLoading: _isChallenging,
                    onPressed: _isChallenging
                        ? null
                        : () => _sendChallenge(widget.suggestedOpponent!),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NextBadgeTargetTile extends StatelessWidget {
  final BadgeEntity badge;

  const _NextBadgeTargetTile({required this.badge});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = S.of(context);
    final meta = ProfileUiHelpers.badgeMeta(context, badge.id);
    final rarityColor = ProfileUiHelpers.rarityColor(badge.rarity);
    final pct = (badge.progress * 100).round();

    return NeuSurface(
      depth: NeuDepth.inset,
      onTap: () => BadgesSectionCard.showBadgeDetails(context, badge),
      padding: const EdgeInsets.all(12),
      borderRadius: AppRadius.wellRadius,
      child: Row(
        children: [
          SvgBadgeEmblem(
            svgPath: meta.svgPath,
            accentColor: rarityColor,
            size: 46,
            isUnlocked: false,
            progress: badge.progress,
            showProgressRing: true,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.arenaNextBadgeLabel(meta.title),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$pct%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: rarityColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  meta.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Expanded(
                      child: NeumorphicProgressBar(
                        value: badge.progress,
                        height: 6,
                        accentColor: rarityColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${badge.currentValue}/${badge.targetValue}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: rarityColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
