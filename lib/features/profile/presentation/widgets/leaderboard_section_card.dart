import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/neumorphic_pill_toggle.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/core/utils/click_throttler.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/friend_request_entity.dart';
import '../../domain/entities/leaderboard_entry_entity.dart';
import '../../domain/entities/rival_duel_entity.dart';
import '../../domain/entities/user_profile_entity.dart';
import 'dialogs/add_rival_dialog.dart';
import 'dialogs/competitor_preview_dialog.dart';
import 'friend_requests_sheet.dart';
import 'leaderboard/leaderboard_podium.dart';
import 'leaderboard/leaderboard_row.dart';
import 'leaderboard/rivals_toolbar.dart';
import 'profile_ui_helpers.dart';

/// Displays the Top 10 leaderboard with 4 mode tabs (Weekly, My League,
/// All-Time, Rivals), top-3 podium, friends toolbar, and competitor preview.
class LeaderboardSectionCard extends StatelessWidget {
  final List<LeaderboardEntryEntity> entries;
  final LeaderboardEntryEntity? currentUserOutsideTopTen;
  final int selectedTab;
  final ValueChanged<int> onTabChanged;
  final bool isGuest;
  final bool isCloudSynced;
  final VoidCallback? onSignInTap;
  final UserProfileEntity? currentUserProfile;
  final Set<String> cheeredTodayUids;
  final Set<String> rivalUids;
  final List<LeaderboardEntryEntity>? friends;
  final List<DuelViewEntity> duels;
  final List<FriendRequestEntity> friendRequests;
  final Future<String?> Function(String friendCode)? onAddRivalByCode;
  final Future<bool> Function(String rivalUid)? onAddRivalByUid;
  final Future<bool> Function(String rivalUid)? onRemoveRival;
  final Future<bool> Function(String targetUid)? onSendCheer;
  final Future<bool> Function(String opponentUid, String opponentName)?
      onChallengeDuel;
  final Future<String?> Function(String friendCode)? onSendFriendRequest;
  final Future<bool> Function(String requestId, bool accept)?
      onRespondToFriendRequest;
  final Future<bool> Function(String requestId)? onCancelFriendRequest;

  const LeaderboardSectionCard({
    super.key,
    required this.entries,
    this.currentUserOutsideTopTen,
    required this.selectedTab,
    required this.onTabChanged,
    required this.isGuest,
    required this.isCloudSynced,
    this.onSignInTap,
    this.currentUserProfile,
    this.cheeredTodayUids = const {},
    this.rivalUids = const {},
    this.friends,
    this.duels = const [],
    this.friendRequests = const [],
    this.onAddRivalByCode,
    this.onAddRivalByUid,
    this.onRemoveRival,
    this.onSendCheer,
    this.onChallengeDuel,
    this.onSendFriendRequest,
    this.onRespondToFriendRequest,
    this.onCancelFriendRequest,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = S.of(context);
    final bool showWeekly = selectedTab != 2;
    final bool isRivalsTab = selectedTab == 3;
    final bool showPromotionZone = selectedTab == 0 || selectedTab == 1;

    final List<LeaderboardEntryEntity> currentFriends = friends ??
        (isRivalsTab
            ? entries.where((e) => !e.isCurrentUser).toList()
            : const []);

    final List<LeaderboardEntryEntity> sortedTopTen =
        entries.take(10).toList();
    final int leaderScore = sortedTopTen.isEmpty
        ? 0
        : (showWeekly
              ? sortedTopTen.first.weeklyXp
              : sortedTopTen.first.totalXp);
    final bool hasPodium = sortedTopTen.length >= 2;
    final List<LeaderboardEntryEntity> remainingRows =
        hasPodium ? sortedTopTen.skip(3).toList() : sortedTopTen;

    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgSectionHeader(
            svgPath: 'assets/svg/badges/badge_weekly_champ.svg',
            accentColor: context.appColors.warning,
            title: l10n.leaderboardTopTenTitle,
            trailing: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                NeuChip(
                  label: l10n.leaderboardTopTenBadge,
                  color: context.appColors.warning,
                ),
                NeuChip(
                  label: isCloudSynced
                      ? l10n.profileCloudSynced
                      : l10n.profileLocalOnly,
                  icon: isCloudSynced
                      ? Icons.cloud_done_rounded
                      : Icons.offline_bolt_rounded,
                  color: isCloudSynced
                      ? context.appColors.success
                      : colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),

          if (isGuest) ...[
            NeuSurface(
              depth: NeuDepth.inset,
              padding: const EdgeInsets.all(14),
              borderRadius: AppRadius.wellRadius,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SvgPicture.asset(
                        'assets/svg/badges/league_gold.svg',
                        width: 22,
                        height: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.profileGuestBannerTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.profileGuestBannerDesc,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (onSignInTap != null) ...[
                    const SizedBox(height: 12),
                    NeumorphicButton(
                      text: l10n.loginToAccount,
                      height: 42,
                      onPressed: onSignInTap?.throttle(),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1.0);
              final bool fitsExpanded =
                  constraints.maxWidth >= 340 && textScale <= 1.15;
              final toggle = NeumorphicPillToggle(
                options: [
                  l10n.profileTabWeekly,
                  l10n.profileTabMyLeague,
                  l10n.profileTabAllTime,
                  l10n.profileTabRivals,
                ],
                selectedIndex: selectedTab.clamp(0, 3),
                onSelect: onTabChanged,
                isExpanded: fitsExpanded,
                height: 38,
              );
              if (fitsExpanded) return toggle;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: toggle,
              );
            },
          ),
          const SizedBox(height: 14),

          if (isRivalsTab && !isGuest) ...[
            RivalsToolbar(
              friendCode: currentUserProfile?.friendCode,
              isGuest: isGuest,
              pendingRequestsCount: friendRequests
                  .where(
                    (r) =>
                        r.isIncomingFor(currentUserProfile?.uid ?? '') &&
                        r.isPending,
                  )
                  .length,
              friendsCount: currentFriends.length,
              onRequestsTap: (onRespondToFriendRequest != null &&
                      onCancelFriendRequest != null)
                  ? () => FriendRequestsSheet.show(
                        context,
                        friends: currentFriends,
                        requests: friendRequests,
                        currentUid: currentUserProfile?.uid ?? '',
                        onRespond: onRespondToFriendRequest!,
                        onCancel: onCancelFriendRequest!,
                        onRemoveFriend: onRemoveRival,
                        onAddFriendTap: (onSendFriendRequest != null ||
                                onAddRivalByCode != null)
                            ? () {
                                Navigator.of(context).pop();
                                _showAddRivalDialog(context);
                              }
                            : null,
                      )
                  : null,
            ),
            const SizedBox(height: 12),
          ],

          if (sortedTopTen.isEmpty || (isRivalsTab && sortedTopTen.length <= 1))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  isRivalsTab
                      ? l10n.rivalsEmptyHint
                      : l10n.profileLeaderboardEmpty,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else ...[
            if (hasPodium) ...[
              LeaderboardPodium(
                topEntries: sortedTopTen.take(3).toList(),
                showWeeklyScore: showWeekly,
                leaderScore: leaderScore,
                rivalUids: rivalUids,
                onEntryTap: (entry) => _openCompetitorPreview(context, entry),
              ),
              if (remainingRows.isNotEmpty) const SizedBox(height: 14),
            ],
            Column(
              children: remainingRows
                  .map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: LeaderboardRow(
                        entry: entry,
                        showWeeklyScore: showWeekly,
                        leaderScore: leaderScore,
                        inPromotionZone: showPromotionZone && entry.rank <= 3,
                        isRival: rivalUids.contains(entry.uid),
                        onTap: () {
                          _openCompetitorPreview(context, entry);
                        }.throttle(),
                      ),
                    ),
                  )
                  .toList(),
            ),
            if (currentUserOutsideTopTen != null) ...[
              const SizedBox(height: 6),
              Divider(
                color: ThemeUtils.subtleBorderColor(
                  theme.brightness == Brightness.dark,
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  l10n.leaderboardYourPosition,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ),
              LeaderboardRow(
                entry: currentUserOutsideTopTen!,
                showWeeklyScore: showWeekly,
                leaderScore: leaderScore,
                inPromotionZone: false,
                isRival: rivalUids.contains(currentUserOutsideTopTen!.uid),
                onTap: () => _openCompetitorPreview(
                  context,
                  currentUserOutsideTopTen!,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Future<void> _showAddRivalDialog(BuildContext context) async {
    final l10n = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final handler = onAddRivalByCode ?? onSendFriendRequest;
    if (handler == null) return;
    final added = await AddRivalDialog.show(context, onAdd: handler);
    if (added == true && context.mounted) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            onAddRivalByCode != null
                ? l10n.rivalsAddedSuccess
                : l10n.friendRequestSentSuccess,
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _openCompetitorPreview(
    BuildContext context,
    LeaderboardEntryEntity entry,
  ) {
    final String currentUid = currentUserProfile?.uid ?? '';
    FriendRequestEntity? existingRequest;
    for (final r in friendRequests) {
      if ((r.senderUid == entry.uid && r.targetUid == currentUid) ||
          (r.targetUid == entry.uid && r.senderUid == currentUid)) {
        existingRequest = r;
        break;
      }
    }
    DuelViewEntity? existingDuel;
    for (final d in duels) {
      if (d.opponent.uid == entry.uid ||
          d.duel.challengerUid == entry.uid ||
          d.duel.opponentUid == entry.uid) {
        existingDuel = d;
        break;
      }
    }

    CompetitorPreviewDialog.show(
      context,
      entry: entry,
      currentUserProfile: currentUserProfile,
      isGuest: isGuest,
      alreadyCheered: cheeredTodayUids.contains(entry.uid),
      isRival: rivalUids.contains(entry.uid),
      existingRequest: existingRequest,
      existingDuel: existingDuel,
      onAddRivalByUid: onAddRivalByUid,
      onRemoveRival: onRemoveRival,
      onSendCheer: onSendCheer,
      onChallengeDuel: onChallengeDuel,
      onSendFriendRequest: onSendFriendRequest,
      onRespondToFriendRequest: onRespondToFriendRequest,
    );
  }
}
