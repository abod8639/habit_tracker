import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/neumorphic_input.dart';
import 'package:habit_tracker/core/components/neumorphic_pill_toggle.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/friend_request_entity.dart';
import '../../domain/entities/leaderboard_entry_entity.dart';
import '../../domain/entities/rival_duel_entity.dart';
import '../../domain/entities/user_profile_entity.dart';
import 'friend_requests_sheet.dart';
import 'profile_ui_helpers.dart';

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

    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgSectionHeader(
            svgPath: 'assets/svg/badges/badge_weekly_champ.svg',
            accentColor: const Color(0xFFF59E0B),
            title: l10n.leaderboardTopTenTitle,
            trailing: Wrap(
              spacing: 6,
              children: [
                NeuChip(
                  label: l10n.leaderboardTopTenBadge,
                  color: const Color(0xFFF59E0B),
                ),
                NeuChip(
                  label: isCloudSynced
                      ? l10n.profileCloudSynced
                      : l10n.profileLocalOnly,
                  icon: isCloudSynced
                      ? Icons.cloud_done_rounded
                      : Icons.offline_bolt_rounded,
                  color: isCloudSynced
                      ? const Color(0xFF10B981)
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
                      onPressed: onSignInTap,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          NeumorphicPillToggle(
            options: [
              l10n.profileTabWeekly,
              l10n.profileTabMyLeague,
              l10n.profileTabAllTime,
              l10n.profileTabRivals,
            ],
            selectedIndex: selectedTab.clamp(0, 3),
            onSelect: onTabChanged,
            isExpanded: true,
            height: 38,
          ),
          const SizedBox(height: 14),

          if (isRivalsTab) ...[
            _RivalsToolbar(
              friendCode: currentUserProfile?.friendCode,
              isGuest: isGuest,
              pendingRequestsCount: friendRequests
                  .where((r) =>
                      r.isIncomingFor(currentUserProfile?.uid ?? '') &&
                      r.isPending)
                  .length,
              friendsCount: currentFriends.length,
              onRequestsTap: (!isGuest &&
                      onRespondToFriendRequest != null &&
                      onCancelFriendRequest != null)
                  ? () => FriendRequestsSheet.show(
                        context,
                        friends: currentFriends,
                        requests: friendRequests,
                        currentUid: currentUserProfile?.uid ?? '',
                        onRespond: onRespondToFriendRequest!,
                        onCancel: onCancelFriendRequest!,
                        onRemoveFriend: onRemoveRival,
                      )
                  : null,
              onAddRivalTap: (!isGuest &&
                      (onSendFriendRequest != null ||
                          onAddRivalByCode != null))
                  ? () => _showAddRivalDialog(context)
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
            if (sortedTopTen.length >= 2) ...[
              _TopThreePodium(
                topEntries: sortedTopTen.take(3).toList(),
                showWeeklyScore: showWeekly,
                leaderScore: leaderScore,
                rivalUids: rivalUids,
                onEntryTap: (entry) => _showCompetitorPreview(context, entry),
              ),
              const SizedBox(height: 16),
            ],
            Column(
              children: sortedTopTen
                  .map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _LeaderboardRow(
                        entry: entry,
                        showWeeklyScore: showWeekly,
                        leaderScore: leaderScore,
                        inPromotionZone: showPromotionZone && entry.rank <= 3,
                        isRival: rivalUids.contains(entry.uid),
                        onTap: () => _showCompetitorPreview(context, entry),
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
              _LeaderboardRow(
                entry: currentUserOutsideTopTen!,
                showWeeklyScore: showWeekly,
                leaderScore: leaderScore,
                inPromotionZone: false,
                isRival: rivalUids.contains(currentUserOutsideTopTen!.uid),
                onTap: () =>
                    _showCompetitorPreview(context, currentUserOutsideTopTen!),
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
    final added = await showDialog<bool>(
      context: context,
      builder: (_) => _AddRivalDialog(onAdd: handler),
    );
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

  void _showCompetitorPreview(
    BuildContext context,
    LeaderboardEntryEntity entry,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final leagueMeta = ProfileUiHelpers.leagueMeta(context, entry.league);
    final titleMeta = ProfileUiHelpers.titleMeta(
      context,
      entry.equippedTitleId,
    );
    final levelData = entry.levelBreakdown;
    final String currentUid = currentUserProfile?.uid ?? '';
    final bool canInteract = !isGuest && !entry.isCurrentUser;
    final bool alreadyCheered = cheeredTodayUids.contains(entry.uid);
    final bool isRival = rivalUids.contains(entry.uid);
    final bool canSeeProgress =
        !entry.isPrivate || entry.isCurrentUser || isRival;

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
    final String duelButtonLabel = switch (existingDuel?.duel.status) {
      DuelStatus.pending => l10n.duelStatusPending,
      DuelStatus.active => l10n.duelStatusActive,
      DuelStatus.declined => l10n.duelStatusDeclined,
      null => l10n.duelChallengeButton,
    };

    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 380),
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
          decoration: BoxDecoration(
            borderRadius: AppRadius.dialogRadius,
            gradient: ThemeUtils.softGradient(
              baseColor: theme.cardColor,
              isDark: isDark,
            ),
            border: Border.all(
              color: leagueMeta.color.withValues(alpha: isDark ? 0.45 : 0.35),
              width: 1.4,
            ),
            boxShadow: AppShadows.softCard(isDark: isDark),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FramedProfileAvatar(
                  displayName: entry.displayName,
                  photoUrl: entry.photoUrl,
                  level: entry.level,
                  equippedFrameId: entry.equippedFrameId,
                  league: entry.league,
                  size: 62,
                ),
                const SizedBox(height: 8),
                Text(
                  entry.displayName,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (entry.bio != null && entry.bio!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    entry.bio!,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  alignment: WrapAlignment.center,
                  children: [
                    NeuChip(
                      label: '#${entry.rank}',
                      color: colorScheme.primary,
                    ),
                    SvgNeuPill(
                      label: titleMeta.title,
                      svgPath: titleMeta.svgPath,
                      color: titleMeta.color,
                    ),
                    SvgNeuPill(
                      label: l10n.profileLevelLabel(entry.level),
                      svgPath: 'assets/svg/badges/badge_xp_master.svg',
                      color: colorScheme.primary,
                    ),
                    SvgNeuPill(
                      label: leagueMeta.title,
                      svgPath: leagueMeta.svgPath,
                      color: leagueMeta.color,
                    ),
                    if (entry.cheerCount > 0)
                      NeuChip(
                        label: l10n.cheersCountLabel(entry.cheerCount),
                        icon: Icons.local_fire_department_rounded,
                        color: const Color(0xFFFF6D00),
                      ),
                  ],
                ),
                if (entry.pinnedBadgeIds.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: entry.pinnedBadgeIds.map((badgeId) {
                      final bMeta = ProfileUiHelpers.badgeMeta(
                        context,
                        badgeId,
                      );
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Tooltip(
                          message: bMeta.title,
                          child: Container(
                            width: 30,
                            height: 30,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: leagueMeta.color.withValues(alpha: 0.14),
                              border: Border.all(
                                color: leagueMeta.color.withValues(alpha: 0.45),
                              ),
                            ),
                            child: SvgPicture.asset(bMeta.svgPath),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
                if (!canSeeProgress) ...[
                  const SizedBox(height: 12),
                  NeuSurface(
                    depth: NeuDepth.inset,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16,
                    ),
                    borderRadius: AppRadius.wellRadius,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.lock_person_rounded,
                              size: 22,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.profilePrivacyPrivate,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.profilePrivateNotice,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (canInteract) ...[
                          const SizedBox(height: 12),
                          if (existingRequest != null &&
                              existingRequest.isPending)
                            if (existingRequest.isIncomingFor(currentUid) &&
                                onRespondToFriendRequest != null)
                              Row(
                                children: [
                                  Expanded(
                                    child: NeumorphicButton(
                                      text: l10n.friendRequestAccept,
                                      height: 36,
                                      accentColor: const Color(0xFF10B981),
                                      onPressed: () async {
                                        Navigator.of(dialogContext).pop();
                                        await onRespondToFriendRequest!(
                                          existingRequest!.id,
                                          true,
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: NeumorphicButton(
                                      text: l10n.friendRequestDecline,
                                      height: 36,
                                      isPrimary: false,
                                      onPressed: () async {
                                        Navigator.of(dialogContext).pop();
                                        await onRespondToFriendRequest!(
                                          existingRequest!.id,
                                          false,
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              )
                            else
                              NeuChip(
                                label: l10n.friendRequestPendingBadge,
                                icon: Icons.schedule_rounded,
                                color: const Color(0xFFF59E0B),
                              )
                          else if (onSendFriendRequest != null)
                            NeumorphicButton(
                              text: l10n.friendRequestSend,
                              icon: Icons.person_add_alt_1_rounded,
                              height: 38,
                              accentColor: const Color(0xFF10B981),
                              onPressed: () async {
                                final messenger =
                                    ScaffoldMessenger.of(context);
                                Navigator.of(dialogContext).pop();
                                final targetCode =
                                    entry.friendCode ?? entry.uid;
                                final err =
                                    await onSendFriendRequest!(targetCode);
                                if (context.mounted) {
                                  messenger.hideCurrentSnackBar();
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        err ?? l10n.friendRequestSentSuccess,
                                      ),
                                      backgroundColor:
                                          err != null ? colorScheme.error : null,
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                }
                              },
                            ),
                        ],
                      ],
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          l10n.profileLevelLabel(entry.level),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.profileXpProgress(
                            levelData.xpIntoLevel,
                            levelData.xpForNext,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: leagueMeta.color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  NeumorphicProgressBar(
                    value: entry.levelProgress,
                    height: 6,
                    accentColor: leagueMeta.color,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _PreviewStatTile(
                          label: l10n.profileWeeklyXp,
                          value: '${entry.weeklyXp}',
                          svgPath: ProfileUiHelpers.lightningSvg,
                          sublabel: (currentUserProfile != null &&
                                  !entry.isCurrentUser)
                              ? '${l10n.competitorCompareYou}: ${currentUserProfile!.weeklyXp}'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _PreviewStatTile(
                          label: l10n.profileTotalXp,
                          value: '${entry.totalXp}',
                          svgPath: 'assets/svg/badges/badge_xp_master.svg',
                          sublabel: (currentUserProfile != null &&
                                  !entry.isCurrentUser)
                              ? '${l10n.competitorCompareYou}: ${currentUserProfile!.totalXp}'
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _PreviewStatTile(
                          label: l10n.profileCurrentStreak,
                          value: l10n.streakDay(entry.currentStreak),
                          svgPath: ProfileUiHelpers.flameSvg,
                          sublabel: (currentUserProfile != null &&
                                  !entry.isCurrentUser)
                              ? '${l10n.competitorCompareYou}: ${l10n.streakDay(currentUserProfile!.currentStreak)}'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _PreviewStatTile(
                          label: l10n.profileBadges,
                          value: '${entry.unlockedBadgesCount}',
                          svgPath: 'assets/svg/badges/badge_weekly_champ.svg',
                        ),
                      ),
                    ],
                  ),
                ],
                if (canInteract &&
                    (onSendCheer != null || onChallengeDuel != null)) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (onSendCheer != null)
                        Expanded(
                          child: NeumorphicButton(
                            text: alreadyCheered
                                ? l10n.cheeredTodayLabel
                                : l10n.cheerButtonLabel,
                            icon: Icons.local_fire_department_rounded,
                            isPrimary: !alreadyCheered,
                            accentColor: const Color(0xFFFF6D00),
                            height: 38,
                            onPressed: alreadyCheered
                                ? null
                                : () async {
                                    final messenger = ScaffoldMessenger.of(
                                      context,
                                    );
                                    Navigator.of(dialogContext).pop();
                                    final ok = await onSendCheer!(entry.uid);
                                    if (ok && context.mounted) {
                                      messenger.hideCurrentSnackBar();
                                      messenger.showSnackBar(
                                        SnackBar(
                                          content: Text(l10n.cheerSentSuccess),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    }
                                  },
                          ),
                        ),
                      if (onSendCheer != null && onChallengeDuel != null)
                        const SizedBox(width: 8),
                      if (onChallengeDuel != null)
                        Expanded(
                          child: NeumorphicButton(
                            text: duelButtonLabel,
                            icon: Icons.flash_on_rounded,
                            isPrimary: existingDuel == null,
                            accentColor: const Color(0xFFEC4899),
                            height: 38,
                            onPressed: existingDuel != null
                                ? null
                                : () async {
                                    final messenger = ScaffoldMessenger.of(
                                      context,
                                    );
                                    Navigator.of(dialogContext).pop();
                                    final ok = await onChallengeDuel!(
                                      entry.uid,
                                      entry.displayName,
                                    );
                                    if (ok && context.mounted) {
                                      messenger.hideCurrentSnackBar();
                                      messenger.showSnackBar(
                                        SnackBar(
                                          content: Text(l10n.duelSentSuccess),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    }
                                  },
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 6),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    if (canInteract &&
                        ((!isRival && onAddRivalByUid != null) ||
                            (isRival && onRemoveRival != null)))
                      TextButton.icon(
                        onPressed: () async {
                          if (isRival) {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (c) => AlertDialog(
                                title: Text(l10n.unfriendConfirmTitle),
                                content: Text(
                                  l10n.unfriendConfirmMessage(entry.displayName),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(c).pop(false),
                                    child: Text(
                                      MaterialLocalizations.of(c).cancelButtonLabel,
                                    ),
                                  ),
                                  FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFFEF4444),
                                    ),
                                    onPressed: () => Navigator.of(c).pop(true),
                                    child: Text(l10n.unfriendButton),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true && dialogContext.mounted) {
                              Navigator.of(dialogContext).pop();
                              await onRemoveRival!(entry.uid);
                            }
                          } else {
                            Navigator.of(dialogContext).pop();
                            await onAddRivalByUid!(entry.uid);
                          }
                        },
                        icon: Icon(
                          isRival
                              ? Icons.person_remove_outlined
                              : Icons.person_add_alt_1_rounded,
                          size: 16,
                          color: isRival
                              ? const Color(0xFFEF4444)
                              : colorScheme.primary,
                        ),
                        label: Text(
                          isRival
                              ? l10n.unfriendButton
                              : l10n.rivalsAddButton,
                          style: TextStyle(
                            color: isRival
                                ? const Color(0xFFEF4444)
                                : colorScheme.primary,
                          ),
                        ),
                      ),
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: Text(
                        MaterialLocalizations.of(dialogContext).closeButtonLabel,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RivalsToolbar extends StatelessWidget {
  final String? friendCode;
  final bool isGuest;
  final int pendingRequestsCount;
  final int friendsCount;
  final VoidCallback? onRequestsTap;
  final VoidCallback? onAddRivalTap;

  const _RivalsToolbar({
    this.friendCode,
    required this.isGuest,
    this.pendingRequestsCount = 0,
    this.friendsCount = 0,
    this.onRequestsTap,
    this.onAddRivalTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = S.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (!isGuest && friendCode != null)
          GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: friendCode!));
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.profileFriendCodeCopied),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: NeuChip(
              label: l10n.profileFriendCodeLabel(friendCode!),
              icon: Icons.copy_rounded,
              color: colorScheme.primary,
            ),
          ),
        if (onRequestsTap != null)
          GestureDetector(
            onTap: onRequestsTap,
            child: NeuChip(
              label: pendingRequestsCount > 0
                  ? '${l10n.friendRequestsButtonLabel} ($pendingRequestsCount)'
                  : (friendsCount > 0
                      ? '${l10n.friendsTabTitle} ($friendsCount)'
                      : l10n.friendsAndRequestsTitle),
              icon: pendingRequestsCount > 0
                  ? Icons.mark_email_unread_rounded
                  : Icons.people_alt_rounded,
              color: pendingRequestsCount > 0
                  ? const Color(0xFFEF4444)
                  : colorScheme.onSurfaceVariant,
              depth: NeuDepth.raised,
            ),
          ),
        if (onAddRivalTap != null)
          GestureDetector(
            onTap: onAddRivalTap,
            child: NeuChip(
              label: l10n.rivalsAddButton,
              icon: Icons.person_add_alt_1_rounded,
              color: const Color(0xFF10B981),
              depth: NeuDepth.raised,
            ),
          ),
      ],
    );
  }
}

class _AddRivalDialog extends StatefulWidget {
  final Future<String?> Function(String friendCode) onAdd;

  const _AddRivalDialog({required this.onAdd});

  @override
  State<_AddRivalDialog> createState() => _AddRivalDialogState();
}

class _AddRivalDialogState extends State<_AddRivalDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _isSaving = false;
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    final code = _controller.text.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() => _errorText = S.of(context).rivalsAddDialogHint);
      return;
    }
    setState(() {
      _isSaving = true;
      _errorText = null;
    });
    final error = await widget.onAdd(code);
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _isSaving = false;
        _errorText = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 360),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: AppRadius.dialogRadius,
          gradient: ThemeUtils.softGradient(
            baseColor: theme.cardColor,
            isDark: isDark,
          ),
          boxShadow: AppShadows.softCard(isDark: isDark),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.rivalsAddDialogTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            NeumorphicInput(
              controller: _controller,
              hintText: l10n.rivalsAddDialogHint,
              autofocus: true,
              prefixIcon: Icons.qr_code_rounded,
              inputFormatters: [LengthLimitingTextInputFormatter(16)],
              onChanged: (_) {
                if (_errorText != null) {
                  setState(() => _errorText = null);
                }
              },
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorText!,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: NeumorphicButton(
                    text: l10n.cancel,
                    isPrimary: false,
                    height: 42,
                    onPressed: _isSaving
                        ? null
                        : () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: NeumorphicButton(
                    text: l10n.rivalsAddButton,
                    height: 42,
                    isLoading: _isSaving,
                    onPressed: _isSaving ? null : _submit,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TopThreePodium extends StatelessWidget {
  final List<LeaderboardEntryEntity> topEntries;
  final bool showWeeklyScore;
  final int leaderScore;
  final Set<String> rivalUids;
  final ValueChanged<LeaderboardEntryEntity> onEntryTap;

  const _TopThreePodium({
    required this.topEntries,
    required this.showWeeklyScore,
    required this.leaderScore,
    this.rivalUids = const {},
    required this.onEntryTap,
  });

  @override
  Widget build(BuildContext context) {
    final first = topEntries[0];
    final second = topEntries.length > 1 ? topEntries[1] : null;
    final third = topEntries.length > 2 ? topEntries[2] : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (second != null)
          Expanded(
            child: _PodiumCard(
              entry: second,
              showWeeklyScore: showWeeklyScore,
              leaderScore: leaderScore,
              medalColor: const Color(0xFF94A3B8),
              medalSvgPath: 'assets/svg/badges/league_silver.svg',
              isWinner: false,
              isRival: rivalUids.contains(second.uid),
              onTap: () => onEntryTap(second),
            ),
          ),
        if (second != null) const SizedBox(width: 8),
        Expanded(
          child: _PodiumCard(
            entry: first,
            showWeeklyScore: showWeeklyScore,
            leaderScore: leaderScore,
            medalColor: const Color(0xFFF59E0B),
            medalSvgPath: 'assets/svg/badges/badge_weekly_champ.svg',
            isWinner: true,
            isRival: rivalUids.contains(first.uid),
            onTap: () => onEntryTap(first),
          ),
        ),
        if (third != null) const SizedBox(width: 8),
        if (third != null)
          Expanded(
            child: _PodiumCard(
              entry: third,
              showWeeklyScore: showWeeklyScore,
              leaderScore: leaderScore,
              medalColor: const Color(0xFFCD7F32),
              medalSvgPath: 'assets/svg/badges/league_bronze.svg',
              isWinner: false,
              isRival: rivalUids.contains(third.uid),
              onTap: () => onEntryTap(third),
            ),
          ),
      ],
    );
  }
}

class _PodiumCard extends StatelessWidget {
  final LeaderboardEntryEntity entry;
  final bool showWeeklyScore;
  final int leaderScore;
  final Color medalColor;
  final String medalSvgPath;
  final bool isWinner;
  final bool isRival;
  final VoidCallback onTap;

  const _PodiumCard({
    required this.entry,
    required this.showWeeklyScore,
    required this.leaderScore,
    required this.medalColor,
    required this.medalSvgPath,
    required this.isWinner,
    this.isRival = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final int score = showWeeklyScore ? entry.weeklyXp : entry.totalXp;
    final double progress = leaderScore > 0
        ? (score / leaderScore).clamp(0.0, 1.0)
        : entry.levelProgress;

    return NeuSurface(
      depth: NeuDepth.raised,
      onTap: onTap,
      highlighted: isWinner,
      accentColor: medalColor,
      padding: EdgeInsets.symmetric(
        horizontal: 8,
        vertical: isWinner ? 14 : 10,
      ),
      borderRadius: AppRadius.wellRadius,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            medalSvgPath,
            width: isWinner ? 28 : 22,
            height: isWinner ? 28 : 22,
          ),
          const SizedBox(height: 6),
          FramedProfileAvatar(
            displayName: entry.displayName,
            photoUrl: entry.photoUrl,
            level: entry.level,
            equippedFrameId: entry.equippedFrameId,
            league: entry.league,
            size: isWinner ? 48 : 40,
            showLeagueCrest: false,
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  '#${entry.rank} ${entry.displayName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              if (entry.isPrivate && !entry.isCurrentUser && !isRival) ...[
                const SizedBox(width: 3),
                Icon(
                  Icons.lock_rounded,
                  size: 11,
                  color: medalColor.withValues(alpha: 0.8),
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '$score XP',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: medalColor,
            ),
          ),
          const SizedBox(height: 6),
          NeumorphicProgressBar(
            value: progress,
            height: 5,
            accentColor: medalColor,
          ),
        ],
      ),
    );
  }
}

class _PreviewStatTile extends StatelessWidget {
  final String label;
  final String value;
  final String svgPath;
  final String? sublabel;

  const _PreviewStatTile({
    required this.label,
    required this.value,
    required this.svgPath,
    this.sublabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return NeuSurface(
      depth: NeuDepth.inset,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      borderRadius: AppRadius.wellRadius,
      child: Column(
        children: [
          SvgPicture.asset(
            svgPath,
            width: 18,
            height: 18,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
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
          if (sublabel != null) ...[
            const SizedBox(height: 2),
            Text(
              sublabel!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  final LeaderboardEntryEntity entry;
  final bool showWeeklyScore;
  final int leaderScore;
  final bool inPromotionZone;
  final bool isRival;
  final VoidCallback? onTap;

  const _LeaderboardRow({
    required this.entry,
    required this.showWeeklyScore,
    required this.leaderScore,
    this.inPromotionZone = false,
    this.isRival = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final leagueMeta = ProfileUiHelpers.leagueMeta(context, entry.league);

    final int score = showWeeklyScore ? entry.weeklyXp : entry.totalXp;
    final Color? medalColor = switch (entry.rank) {
      1 => const Color(0xFFF59E0B),
      2 => const Color(0xFF94A3B8),
      3 => const Color(0xFFCD7F32),
      _ => null,
    };
    final String? medalSvg = switch (entry.rank) {
      1 => 'assets/svg/badges/league_gold.svg',
      2 => 'assets/svg/badges/league_silver.svg',
      3 => 'assets/svg/badges/league_bronze.svg',
      _ => null,
    };

    final Color highlightColor = entry.isCurrentUser
        ? colorScheme.primary
        : (medalColor ?? leagueMeta.color);

    final double competitionProgress = leaderScore > 0
        ? (score / leaderScore).clamp(0.0, 1.0)
        : entry.levelProgress;
    final int levelPct = (entry.levelProgress * 100).round();
    final int scorePct = (competitionProgress * 100).round();

    const Color promoEmerald = Color(0xFF10B981);

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.wellRadius,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: entry.isCurrentUser
              ? Color.alphaBlend(
                  colorScheme.primary.withValues(alpha: isDark ? 0.16 : 0.09),
                  theme.cardColor,
                )
              : inPromotionZone
              ? Color.alphaBlend(
                  promoEmerald.withValues(alpha: isDark ? 0.08 : 0.05),
                  ThemeUtils.debossedSurfaceColor(theme.cardColor, isDark),
                )
              : ThemeUtils.debossedSurfaceColor(theme.cardColor, isDark),
          borderRadius: AppRadius.wellRadius,
          border: Border.all(
            color: entry.isCurrentUser
                ? colorScheme.primary.withValues(alpha: 0.45)
                : inPromotionZone
                ? promoEmerald.withValues(alpha: 0.35)
                : ThemeUtils.subtleBorderColor(isDark),
            width: entry.isCurrentUser ? 1.4 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Rank Crest / Number
                Container(
                  width: 30,
                  height: 30,
                  padding: medalSvg != null ? const EdgeInsets.all(4) : null,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: medalColor != null
                        ? medalColor.withValues(alpha: 0.16)
                        : colorScheme.onSurface.withValues(alpha: 0.06),
                  ),
                  child: medalSvg != null
                      ? SvgPicture.asset(medalSvg)
                      : Text(
                          '${entry.rank}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: highlightColor,
                          ),
                        ),
                ),
                const SizedBox(width: 8),

                // Framed Avatar
                FramedProfileAvatar(
                  displayName: entry.displayName,
                  photoUrl: entry.photoUrl,
                  level: entry.level,
                  equippedFrameId: entry.equippedFrameId,
                  league: entry.league,
                  size: 34,
                  showLeagueCrest: false,
                ),
                const SizedBox(width: 8),

                // Name + Level Progress + Streak SVG
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            flex: 2,
                            child: Text(
                              entry.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: entry.isCurrentUser
                                    ? FontWeight.bold
                                    : FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                          if (entry.isPrivate &&
                              !entry.isCurrentUser &&
                              !isRival) ...[
                            const SizedBox(width: 4),
                            Icon(
                              Icons.lock_rounded,
                              size: 13,
                              color: colorScheme.onSurfaceVariant.withValues(
                                alpha: 0.7,
                              ),
                            ),
                          ],
                          if (entry.isCurrentUser) ...[
                            const SizedBox(width: 4),
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary.withValues(
                                    alpha: 0.16,
                                  ),
                                  borderRadius: AppRadius.badgeRadius,
                                ),
                                child: Text(
                                  l10n.profileYouLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 9.5,
                                  ),
                                ),
                              ),
                            ),
                          ] else if (inPromotionZone) ...[
                            const SizedBox(width: 4),
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: promoEmerald.withValues(alpha: 0.15),
                                  borderRadius: AppRadius.badgeRadius,
                                ),
                                child: Text(
                                  l10n.leaderboardTopThreeBadge,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: promoEmerald,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 9.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              l10n.leaderboardLevelProgress(
                                entry.level,
                                levelPct,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          SvgPicture.asset(
                            ProfileUiHelpers.flameSvg,
                            width: 13,
                            height: 13,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${entry.currentStreak}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 6),
                // League SVG Crest + XP Score Pill
                SvgNeuPill(
                  label: '$score XP',
                  svgPath: leagueMeta.svgPath,
                  color: leagueMeta.color,
                  iconSize: 14,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: NeumorphicProgressBar(
                    value: competitionProgress,
                    height: 6,
                    accentColor: highlightColor,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  leaderScore > 0
                      ? l10n.leaderboardScoreProgress(scorePct)
                      : '$levelPct%',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: highlightColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
