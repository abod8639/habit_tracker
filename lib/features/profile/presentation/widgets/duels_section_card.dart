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
import '../../domain/entities/rival_duel_entity.dart';
import 'profile_ui_helpers.dart';

class DuelsSectionCard extends StatefulWidget {
  final List<DuelViewEntity> duels;
  final String currentUid;
  final Future<void> Function(String duelId, bool accept)? onRespondDuel;
  final String? highlightedDuelId;

  const DuelsSectionCard({
    super.key,
    required this.duels,
    required this.currentUid,
    this.onRespondDuel,
    this.highlightedDuelId,
  });

  @override
  State<DuelsSectionCard> createState() => _DuelsSectionCardState();
}

class _DuelsSectionCardState extends State<DuelsSectionCard> {
  final Set<String> _respondingDuelIds = {};
  final ClickThrottler _throttler = ClickThrottler();

  @override
  void dispose() {
    _throttler.dispose();
    super.dispose();
  }

  Future<void> _handleRespond(String duelId, bool accept) async {
    await _throttler.runAsync(() async {
      final handler = widget.onRespondDuel;
      if (handler == null || _respondingDuelIds.contains(duelId)) return;
      if (mounted) {
        setState(() => _respondingDuelIds.add(duelId));
      }
      try {
        await handler(duelId, accept);
      } finally {
        if (mounted) {
          setState(() => _respondingDuelIds.remove(duelId));
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final visibleDuels = widget.duels
        .where((d) => d.duel.status != DuelStatus.declined)
        .toList();
    if (visibleDuels.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final appColors = context.appColors;
    final l10n = S.of(context);
    const Color duelAccent = AppColors.duelPink;

    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgSectionHeader(
            svgPath: ProfileUiHelpers.lightningSvg,
            accentColor: duelAccent,
            title: l10n.duelsSectionTitle,
            trailing: NeuChip(
              label: '${visibleDuels.length}',
              color: duelAccent,
            ),
          ),
          Column(
            children: visibleDuels.map((view) {
              final duel = view.duel;
              final isIncoming = duel.isIncomingFor(widget.currentUid);
              final isBusy = _respondingDuelIds.contains(duel.id);
              final total = view.myWeeklyXp + view.opponentWeeklyXp;
              final myShare = total > 0
                  ? (view.myWeeklyXp / total).clamp(0.05, 0.95)
                  : 0.5;
              final diff = view.xpDifference.abs();
              final statusLabel = switch (duel.status) {
                DuelStatus.pending => l10n.duelStatusPending,
                DuelStatus.active => l10n.duelStatusActive,
                DuelStatus.declined => l10n.duelStatusDeclined,
              };
              final Color statusColor = duel.status == DuelStatus.active
                  ? (view.isLeading ? appColors.success : appColors.warning)
                  : duelAccent;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.wellRadius,
                    border: widget.highlightedDuelId == duel.id
                        ? Border.all(
                            color: duelAccent.withValues(alpha: 0.85),
                            width: 1.8,
                          )
                        : null,
                    boxShadow: widget.highlightedDuelId == duel.id
                        ? [
                            BoxShadow(
                              color: duelAccent.withValues(alpha: 0.25),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                  child: NeuSurface(
                  depth: NeuDepth.inset,
                  padding: const EdgeInsets.all(12),
                  borderRadius: AppRadius.wellRadius,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          FramedProfileAvatar(
                            displayName: view.opponent.displayName,
                            photoUrl: view.opponent.photoUrl,
                            level: view.opponent.level,
                            equippedFrameId: view.opponent.equippedFrameId,
                            league: view.opponent.league,
                            size: 40,
                            showLeagueCrest: false,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.competitorVersus(
                                    l10n.competitorCompareYou,
                                    view.opponent.displayName,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  isIncoming
                                      ? l10n.duelIncomingInvite
                                      : (view.isTied
                                            ? l10n.duelTiedStatus
                                            : (view.isLeading
                                                  ? l10n.duelLeadingStatus(diff)
                                                  : l10n.duelTrailingStatus(
                                                      diff,
                                                    ))),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          NeuChip(label: statusLabel, color: statusColor),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              '${view.myWeeklyXp} XP',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              '${view.opponentWeeklyXp} XP',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: duelAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      NeumorphicProgressBar(
                        value: myShare,
                        height: 7,
                        accentColor: colorScheme.primary,
                      ),
                      if (isIncoming && widget.onRespondDuel != null) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: NeumorphicButton(
                                text: l10n.duelDecline,
                                isPrimary: false,
                                height: 38,
                                onPressed: isBusy
                                    ? null
                                    : () => _handleRespond(duel.id, false),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: NeumorphicButton(
                                text: l10n.duelAccept,
                                height: 38,
                                accentColor: appColors.success,
                                isLoading: isBusy,
                                onPressed: isBusy
                                    ? null
                                    : () => _handleRespond(duel.id, true),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
