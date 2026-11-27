import 'dart:async';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:habit_tracker/core/utils/click_throttler.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../data/datasources/profile_score_calculator.dart';
import '../../domain/entities/league_tier.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../providers/profile_providers.dart';
import 'profile_ui_helpers.dart';

/// Displays the user's weekly league tier stepper, progress toward the next
/// tier, next-rival gap, and weekly XP breakdown.
class LeagueProgressCard extends StatelessWidget {
  final UserProfileEntity profile;
  final NextRivalChallenge? nextRival;
  final VoidCallback? onTapLeague;

  const LeagueProgressCard({
    super.key,
    required this.profile,
    this.nextRival,
    this.onTapLeague,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = S.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final currentLeague = profile.league;
    final currentMeta = ProfileUiHelpers.leagueMeta(context, currentLeague);
    final nextLeague = currentLeague.nextTier;
    final nextMeta = nextLeague != null
        ? ProfileUiHelpers.leagueMeta(context, nextLeague)
        : null;
    final int xpToNext = currentLeague.xpRemainingForNextTier(profile.weeklyXp);
    final double tierProgress = currentLeague.progressInTier(profile.weeklyXp);
    final breakdown = profile.weeklyXpBreakdown;

    return SoftCard(
      padding: const EdgeInsets.all(18),
      onTap: onTapLeague?.throttle(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgSectionHeader(
            svgPath: currentMeta.svgPath,
            accentColor: currentMeta.color,
            title: l10n.leagueArenaTitle,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: _LeagueCountdownChip(accentColor: currentMeta.color),
                ),
                if (onTapLeague != null) ...[
                  const SizedBox(width: 4),
                  Icon(
                    isRtl
                        ? Icons.chevron_left_rounded
                        : Icons.chevron_right_rounded,
                    size: 18,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ],
            ),
          ),

          // 5-League Tier Stepper
          Row(
            children: LeagueTier.values.map((tier) {
              final meta = ProfileUiHelpers.leagueMeta(context, tier);
              final isReached = profile.league.index >= tier.index;
              final isCurrent = profile.league == tier;
              return Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isCurrent
                            ? meta.color.withValues(alpha: 0.22)
                            : isReached
                            ? meta.color.withValues(alpha: 0.10)
                            : colorScheme.onSurface.withValues(alpha: 0.05),
                        border: Border.all(
                          color: isCurrent
                              ? meta.color
                              : isReached
                              ? meta.color.withValues(alpha: 0.45)
                              : colorScheme.onSurface.withValues(alpha: 0.14),
                          width: isCurrent ? 1.8 : 1.0,
                        ),
                      ),
                      child: Opacity(
                        opacity: isReached ? 1.0 : 0.42,
                        child: SvgPicture.asset(meta.svgPath),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${tier.minWeeklyXp}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        fontWeight: isCurrent
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: isCurrent
                            ? meta.color
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  currentMeta.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: currentMeta.color,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 2,
                child: Text(
                  nextMeta != null
                      ? l10n.leagueXpToNext(xpToNext, nextMeta.title)
                      : l10n.leagueMaxReached,
                  textAlign: TextAlign.end,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          NeumorphicProgressBar(
            value: tierProgress,
            height: 8,
            accentColor: currentMeta.color,
          ),

          // Next-Rival Challenge Well
          if (nextRival != null || profile.weeklyRank == 1) ...[
            const SizedBox(height: 14),
            NeuSurface(
              depth: NeuDepth.inset,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              borderRadius: AppRadius.wellRadius,
              child: Row(
                children: [
                  SvgPicture.asset(
                    ProfileUiHelpers.trophySvg,
                    width:  30,
                    height: 30,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      nextRival != null
                          ? l10n.leagueNextRivalGap(
                              nextRival!.xpGap,
                              nextRival!.rival.displayName,
                              nextRival!.targetRank,
                            )
                          : l10n.leagueLeadingFirst,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Weekly XP Breakdown Pills
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              NeuChip(
                label: '${l10n.xpBreakdownBase}: ${breakdown.baseXp}',
                svgPath: ProfileUiHelpers.lightningSvg,
                color: colorScheme.primary,
              ),
              NeuChip(
                label:
                    '${l10n.xpBreakdownPerfect}: +${breakdown.perfectBonusXp}',
                icon: Icons.verified_rounded,
                color: context.appColors.success,
              ),
              NeuChip(
                label:
                    '${l10n.xpBreakdownStreak(breakdown.currentMultiplier.toStringAsFixed(1))}: +${breakdown.streakMultiplierBonusXp}',
                icon: Icons.local_fire_department_rounded,
                color: AppColors.streakFlame,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Isolated countdown timer chip so periodic 30-second updates do not rebuild
/// the entire [LeagueProgressCard].
class _LeagueCountdownChip extends StatefulWidget {
  final Color accentColor;

  const _LeagueCountdownChip({required this.accentColor});

  @override
  State<_LeagueCountdownChip> createState() => _LeagueCountdownChipState();
}

class _LeagueCountdownChipState extends State<_LeagueCountdownChip> {
  Timer? _timer;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();
    _remaining = ProfileScoreCalculator.timeRemainingInWeek(DateTime.now());
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;
      setState(() {
        _remaining = ProfileScoreCalculator.timeRemainingInWeek(DateTime.now());
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NeuChip(
      label: S.of(context).leagueEndsIn(
        ProfileUiHelpers.formatCountdown(context, _remaining),
      ),
      icon: Icons.timer_outlined,
      color: widget.accentColor,
    );
  }
}
