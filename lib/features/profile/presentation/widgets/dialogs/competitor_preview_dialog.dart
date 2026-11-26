import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/friend_request_entity.dart';
import '../../../domain/entities/leaderboard_entry_entity.dart';
import '../../../domain/entities/rival_duel_entity.dart';
import '../../../domain/entities/user_profile_entity.dart';
import '../profile_ui_helpers.dart';

/// Competitor detail dialog with side-by-side comparison and in-place
/// social actions (Cheer, 1v1 Duel, Friend Request, Unfriend).
class CompetitorPreviewDialog extends StatefulWidget {
  final LeaderboardEntryEntity entry;
  final UserProfileEntity? currentUserProfile;
  final bool isGuest;
  final bool alreadyCheered;
  final bool isRival;
  final FriendRequestEntity? existingRequest;
  final DuelViewEntity? existingDuel;
  final Future<bool> Function(String rivalUid)? onAddRivalByUid;
  final Future<bool> Function(String rivalUid)? onRemoveRival;
  final Future<bool> Function(String targetUid)? onSendCheer;
  final Future<bool> Function(String opponentUid, String opponentName)?
      onChallengeDuel;
  final Future<String?> Function(String friendCode)? onSendFriendRequest;
  final Future<bool> Function(String requestId, bool accept)?
      onRespondToFriendRequest;

  const CompetitorPreviewDialog({
    super.key,
    required this.entry,
    this.currentUserProfile,
    required this.isGuest,
    required this.alreadyCheered,
    required this.isRival,
    this.existingRequest,
    this.existingDuel,
    this.onAddRivalByUid,
    this.onRemoveRival,
    this.onSendCheer,
    this.onChallengeDuel,
    this.onSendFriendRequest,
    this.onRespondToFriendRequest,
  });

  /// Opens [CompetitorPreviewDialog] for [entry].
  static Future<void> show(
    BuildContext context, {
    required LeaderboardEntryEntity entry,
    UserProfileEntity? currentUserProfile,
    required bool isGuest,
    required bool alreadyCheered,
    required bool isRival,
    FriendRequestEntity? existingRequest,
    DuelViewEntity? existingDuel,
    Future<bool> Function(String rivalUid)? onAddRivalByUid,
    Future<bool> Function(String rivalUid)? onRemoveRival,
    Future<bool> Function(String targetUid)? onSendCheer,
    Future<bool> Function(String opponentUid, String opponentName)?
        onChallengeDuel,
    Future<String?> Function(String friendCode)? onSendFriendRequest,
    Future<bool> Function(String requestId, bool accept)?
        onRespondToFriendRequest,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => CompetitorPreviewDialog(
        entry: entry,
        currentUserProfile: currentUserProfile,
        isGuest: isGuest,
        alreadyCheered: alreadyCheered,
        isRival: isRival,
        existingRequest: existingRequest,
        existingDuel: existingDuel,
        onAddRivalByUid: onAddRivalByUid,
        onRemoveRival: onRemoveRival,
        onSendCheer: onSendCheer,
        onChallengeDuel: onChallengeDuel,
        onSendFriendRequest: onSendFriendRequest,
        onRespondToFriendRequest: onRespondToFriendRequest,
      ),
    );
  }

  @override
  State<CompetitorPreviewDialog> createState() =>
      _CompetitorPreviewDialogState();
}

class _CompetitorPreviewDialogState extends State<CompetitorPreviewDialog> {
  late bool _alreadyCheered;
  late bool _isRival;
  late int _cheerCount;
  DuelStatus? _duelStatus;
  FriendRequestEntity? _request;
  bool _requestSentLocally = false;

  bool _isSendingCheer = false;
  bool _isSendingDuel = false;
  bool _isSendingSocial = false;
  String? _inlineFeedback;
  bool _inlineFeedbackIsError = false;

  @override
  void initState() {
    super.initState();
    _alreadyCheered = widget.alreadyCheered;
    _isRival = widget.isRival;
    _cheerCount = widget.entry.cheerCount;
    _duelStatus = widget.existingDuel?.duel.status;
    _request = widget.existingRequest;
  }

  void _setFeedback(String message, {bool isError = false}) {
    setState(() {
      _inlineFeedback = message;
      _inlineFeedbackIsError = isError;
    });
  }

  Future<void> _handleCheer() async {
    final handler = widget.onSendCheer;
    if (handler == null || _alreadyCheered || _isSendingCheer) return;
    final l10n = S.of(context);
    setState(() {
      _isSendingCheer = true;
      _inlineFeedback = null;
    });
    final ok = await handler(widget.entry.uid);
    if (!mounted) return;
    setState(() {
      _isSendingCheer = false;
      if (ok) {
        _alreadyCheered = true;
        _cheerCount += 1;
        _inlineFeedback = l10n.cheerSentSuccess;
        _inlineFeedbackIsError = false;
      } else {
        _inlineFeedback = l10n.somethingWentWrong;
        _inlineFeedbackIsError = true;
      }
    });
  }

  Future<void> _handleChallengeDuel() async {
    final handler = widget.onChallengeDuel;
    if (handler == null || _duelStatus != null || _isSendingDuel) return;
    final l10n = S.of(context);
    setState(() {
      _isSendingDuel = true;
      _inlineFeedback = null;
    });
    final ok = await handler(widget.entry.uid, widget.entry.displayName);
    if (!mounted) return;
    setState(() {
      _isSendingDuel = false;
      if (ok) {
        _duelStatus = DuelStatus.pending;
        _inlineFeedback = l10n.duelSentSuccess;
        _inlineFeedbackIsError = false;
      } else {
        _inlineFeedback = l10n.somethingWentWrong;
        _inlineFeedbackIsError = true;
      }
    });
  }

  Future<void> _handleSendFriendRequest() async {
    final handler = widget.onSendFriendRequest;
    if (handler == null || _isSendingSocial) return;
    final l10n = S.of(context);
    setState(() {
      _isSendingSocial = true;
      _inlineFeedback = null;
    });
    final targetCode = widget.entry.friendCode ?? widget.entry.uid;
    final err = await handler(targetCode);
    if (!mounted) return;
    setState(() {
      _isSendingSocial = false;
      if (err == null) {
        _requestSentLocally = true;
        _inlineFeedback = l10n.friendRequestSentSuccess;
        _inlineFeedbackIsError = false;
      } else {
        _inlineFeedback = err;
        _inlineFeedbackIsError = true;
      }
    });
  }

  Future<void> _handleRespondFriendRequest(bool accept) async {
    final handler = widget.onRespondToFriendRequest;
    final req = _request;
    if (handler == null || req == null || _isSendingSocial) return;
    final l10n = S.of(context);
    setState(() {
      _isSendingSocial = true;
      _inlineFeedback = null;
    });
    final ok = await handler(req.id, accept);
    if (!mounted) return;
    setState(() {
      _isSendingSocial = false;
      if (ok) {
        _request = null;
        if (accept) _isRival = true;
        _inlineFeedback = accept
            ? l10n.friendRequestAcceptedSuccess
            : l10n.friendRequestDeclinedSuccess;
        _inlineFeedbackIsError = false;
      } else {
        _inlineFeedback = l10n.somethingWentWrong;
        _inlineFeedbackIsError = true;
      }
    });
  }

  Future<void> _handleRivalToggle() async {
    if (_isSendingSocial) return;
    final l10n = S.of(context);

    if (_isRival) {
      if (widget.onRemoveRival == null) return;
      final confirmed = await _confirmUnfriendDialog(context);
      if (confirmed != true || !mounted) return;

      setState(() {
        _isSendingSocial = true;
        _inlineFeedback = null;
      });
      final ok = await widget.onRemoveRival!(widget.entry.uid);
      if (!mounted) return;
      setState(() {
        _isSendingSocial = false;
        if (ok) {
          _isRival = false;
          _inlineFeedback = l10n.unfriendSuccess;
          _inlineFeedbackIsError = false;
        } else {
          _inlineFeedback = l10n.somethingWentWrong;
          _inlineFeedbackIsError = true;
        }
      });
    } else {
      if (widget.onAddRivalByUid == null) return;
      setState(() {
        _isSendingSocial = true;
        _inlineFeedback = null;
      });
      final ok = await widget.onAddRivalByUid!(widget.entry.uid);
      if (!mounted) return;
      setState(() {
        _isSendingSocial = false;
        if (ok) {
          _isRival = true;
          _inlineFeedback = l10n.rivalsAddedSuccess;
          _inlineFeedbackIsError = false;
        } else {
          _setFeedback(l10n.somethingWentWrong, isError: true);
        }
      });
    }
  }

  Future<bool?> _confirmUnfriendDialog(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);

    return showDialog<bool>(
      context: context,
      builder: (dialogCtx) => Dialog(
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
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFEF4444).withValues(alpha: 0.16),
                ),
                child: const Icon(
                  Icons.person_remove_rounded,
                  color: Color(0xFFEF4444),
                  size: 26,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.unfriendConfirmTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.unfriendConfirmMessage(widget.entry.displayName),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: NeumorphicButton(
                      text: MaterialLocalizations.of(dialogCtx).cancelButtonLabel,
                      height: 40,
                      isPrimary: false,
                      onPressed: () => Navigator.of(dialogCtx).pop(false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: NeumorphicButton(
                      text: l10n.unfriendButton,
                      height: 40,
                      accentColor: const Color(0xFFEF4444),
                      onPressed: () => Navigator.of(dialogCtx).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final entry = widget.entry;
    final leagueMeta = ProfileUiHelpers.leagueMeta(context, entry.league);
    final titleMeta = ProfileUiHelpers.titleMeta(context, entry.equippedTitleId);
    final levelData = entry.levelBreakdown;
    final String currentUid = widget.currentUserProfile?.uid ?? '';
    final bool canInteract = !widget.isGuest && !entry.isCurrentUser;
    final bool canSeeProgress =
        !entry.isPrivate || entry.isCurrentUser || _isRival;

    final String duelButtonLabel = switch (_duelStatus) {
      DuelStatus.pending => l10n.duelStatusPending,
      DuelStatus.active => l10n.duelStatusActive,
      DuelStatus.declined => l10n.duelStatusDeclined,
      null => l10n.duelChallengeButton,
    };

    return Dialog(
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
                  if (_cheerCount > 0)
                    NeuChip(
                      label: l10n.cheersCountLabel(_cheerCount),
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
                    final bMeta = ProfileUiHelpers.badgeMeta(context, badgeId);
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
                        if (_requestSentLocally ||
                            (_request != null && _request!.isPending))
                          if (!_requestSentLocally &&
                              _request!.isIncomingFor(currentUid) &&
                              widget.onRespondToFriendRequest != null)
                            Row(
                              children: [
                                Expanded(
                                  child: NeumorphicButton(
                                    text: l10n.friendRequestAccept,
                                    height: 36,
                                    accentColor: const Color(0xFF10B981),
                                    isLoading: _isSendingSocial,
                                    onPressed: _isSendingSocial
                                        ? null
                                        : () =>
                                              _handleRespondFriendRequest(true),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: NeumorphicButton(
                                    text: l10n.friendRequestDecline,
                                    height: 36,
                                    isPrimary: false,
                                    onPressed: _isSendingSocial
                                        ? null
                                        : () => _handleRespondFriendRequest(
                                            false,
                                          ),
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
                        else if (widget.onSendFriendRequest != null)
                          NeumorphicButton(
                            text: l10n.friendRequestSend,
                            icon: Icons.person_add_alt_1_rounded,
                            height: 38,
                            accentColor: const Color(0xFF10B981),
                            isLoading: _isSendingSocial,
                            onPressed: _isSendingSocial
                                ? null
                                : _handleSendFriendRequest,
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
                        sublabel: (widget.currentUserProfile != null &&
                                !entry.isCurrentUser)
                            ? '${l10n.competitorCompareYou}: ${widget.currentUserProfile!.weeklyXp}'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _PreviewStatTile(
                        label: l10n.profileTotalXp,
                        value: '${entry.totalXp}',
                        svgPath: 'assets/svg/badges/badge_xp_master.svg',
                        sublabel: (widget.currentUserProfile != null &&
                                !entry.isCurrentUser)
                            ? '${l10n.competitorCompareYou}: ${widget.currentUserProfile!.totalXp}'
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
                        sublabel: (widget.currentUserProfile != null &&
                                !entry.isCurrentUser)
                            ? '${l10n.competitorCompareYou}: ${l10n.streakDay(widget.currentUserProfile!.currentStreak)}'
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
              if (_inlineFeedback != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.wellRadius,
                    color: (_inlineFeedbackIsError
                            ? colorScheme.error
                            : const Color(0xFF10B981))
                        .withValues(alpha: 0.12),
                  ),
                  child: Text(
                    _inlineFeedback!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: _inlineFeedbackIsError
                          ? colorScheme.error
                          : const Color(0xFF10B981),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              if (canInteract &&
                  (widget.onSendCheer != null ||
                      widget.onChallengeDuel != null)) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (widget.onSendCheer != null)
                      Expanded(
                        child: NeumorphicButton(
                          text: _alreadyCheered
                              ? l10n.cheeredTodayLabel
                              : l10n.cheerButtonLabel,
                          icon: Icons.local_fire_department_rounded,
                          isPrimary: !_alreadyCheered,
                          accentColor: const Color(0xFFFF6D00),
                          height: 38,
                          isLoading: _isSendingCheer,
                          onPressed: (_alreadyCheered || _isSendingCheer)
                              ? null
                              : _handleCheer,
                        ),
                      ),
                    if (widget.onSendCheer != null &&
                        widget.onChallengeDuel != null)
                      const SizedBox(width: 8),
                    if (widget.onChallengeDuel != null)
                      Expanded(
                        child: NeumorphicButton(
                          text: duelButtonLabel,
                          icon: Icons.flash_on_rounded,
                          isPrimary: _duelStatus == null,
                          accentColor: const Color(0xFFEC4899),
                          height: 38,
                          isLoading: _isSendingDuel,
                          onPressed: (_duelStatus != null || _isSendingDuel)
                              ? null
                              : _handleChallengeDuel,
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
                      ((!_isRival && widget.onAddRivalByUid != null) ||
                          (_isRival && widget.onRemoveRival != null)))
                    TextButton.icon(
                      onPressed: _isSendingSocial ? null : _handleRivalToggle,
                      icon: Icon(
                        _isRival
                            ? Icons.person_remove_outlined
                            : Icons.person_add_alt_1_rounded,
                        size: 16,
                        color: _isRival
                            ? const Color(0xFFEF4444)
                            : colorScheme.primary,
                      ),
                      label: Text(
                        _isRival
                            ? l10n.unfriendButton
                            : l10n.rivalsAddButton,
                        style: TextStyle(
                          color: _isRival
                              ? const Color(0xFFEF4444)
                              : colorScheme.primary,
                        ),
                      ),
                    ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      MaterialLocalizations.of(context).closeButtonLabel,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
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
