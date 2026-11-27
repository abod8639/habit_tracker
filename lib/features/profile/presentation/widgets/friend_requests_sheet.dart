import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/friend_request_entity.dart';
import '../../domain/entities/leaderboard_entry_entity.dart';
import 'profile_ui_helpers.dart';

class FriendRequestsSheet extends StatefulWidget {
  final List<LeaderboardEntryEntity> friends;
  final List<FriendRequestEntity> requests;
  final String currentUid;
  final Future<bool> Function(String requestId, bool accept) onRespond;
  final Future<bool> Function(String requestId) onCancel;
  final Future<bool> Function(String rivalUid)? onRemoveFriend;
  final VoidCallback? onAddFriendTap;
  final int? initialTab;

  const FriendRequestsSheet({
    super.key,
    this.friends = const [],
    required this.requests,
    required this.currentUid,
    required this.onRespond,
    required this.onCancel,
    this.onRemoveFriend,
    this.onAddFriendTap,
    this.initialTab,
  });

  static Future<void> show(
    BuildContext context, {
    List<LeaderboardEntryEntity> friends = const [],
    required List<FriendRequestEntity> requests,
    required String currentUid,
    required Future<bool> Function(String requestId, bool accept) onRespond,
    required Future<bool> Function(String requestId) onCancel,
    Future<bool> Function(String rivalUid)? onRemoveFriend,
    VoidCallback? onAddFriendTap,
    int? initialTab,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FriendRequestsSheet(
        friends: friends,
        requests: requests,
        currentUid: currentUid,
        onRespond: onRespond,
        onCancel: onCancel,
        onRemoveFriend: onRemoveFriend,
        onAddFriendTap: onAddFriendTap,
        initialTab: initialTab,
      ),
    );
  }

  @override
  State<FriendRequestsSheet> createState() => _FriendRequestsSheetState();
}

class _FriendRequestsSheetState extends State<FriendRequestsSheet> {
  late int _selectedTab; // 0 = Friends, 1 = Incoming, 2 = Outgoing
  late List<LeaderboardEntryEntity> _friends;
  final Set<String> _processingIds = {};

  @override
  void initState() {
    super.initState();
    _friends = List.of(widget.friends);
    final incomingCount = widget.requests
        .where((r) => r.isIncomingFor(widget.currentUid))
        .length;
    _selectedTab = widget.initialTab ?? (incomingCount > 0 ? 1 : 0);
  }

  @override
  void didUpdateWidget(covariant FriendRequestsSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.friends != widget.friends) {
      _friends = List.of(widget.friends);
    }
  }

  Future<void> _confirmAndRemoveFriend(
    BuildContext context,
    LeaderboardEntryEntity friend,
  ) async {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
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
                l10n.unfriendConfirmMessage(friend.displayName),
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

    if (confirmed == true && mounted) {
      setState(() => _processingIds.add(friend.uid));
      final ok = await widget.onRemoveFriend!(friend.uid);
      if (mounted) {
        setState(() {
          _processingIds.remove(friend.uid);
          if (ok) {
            _friends.removeWhere((f) => f.uid == friend.uid);
          }
        });
        if (ok) {
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(
            SnackBar(
              content: Text(l10n.unfriendSuccess),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);

    final incoming = widget.requests
        .where((r) => r.isIncomingFor(widget.currentUid))
        .toList();
    final outgoing = widget.requests
        .where((r) => r.isOutgoingFor(widget.currentUid))
        .toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.70,
      minChildSize: 0.45,
      maxChildSize: 0.90,
      expand: false,
      builder: (_, scrollController) => Container(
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
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF10B981).withValues(alpha: 0.16),
                    ),
                    child: const Icon(
                      Icons.people_alt_rounded,
                      color: Color(0xFF10B981),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.friendsAndRequestsTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // 3-way Tab selector: Friends (0) | Incoming (1) | Outgoing (2)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildTabButton(
                      index: 0,
                      label: l10n.friendsTabTitle,
                      badgeCount: _friends.length,
                      badgeColor: colorScheme.primary,
                      theme: theme,
                      colorScheme: colorScheme,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildTabButton(
                      index: 1,
                      label: l10n.friendRequestsIncomingTab,
                      badgeCount: incoming.length,
                      badgeColor: const Color(0xFFEF4444),
                      theme: theme,
                      colorScheme: colorScheme,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildTabButton(
                      index: 2,
                      label: l10n.friendRequestsOutgoingTab,
                      badgeCount: outgoing.length,
                      badgeColor: colorScheme.onSurfaceVariant,
                      theme: theme,
                      colorScheme: colorScheme,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _selectedTab == 0
                  ? _buildFriendsList(context, scrollController, l10n, theme, colorScheme)
                  : _buildRequestsList(
                      context,
                      scrollController,
                      _selectedTab == 1 ? incoming : outgoing,
                      _selectedTab == 1,
                      l10n,
                      theme,
                      colorScheme,
                    ),
            ),
            if (widget.onAddFriendTap != null)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: NeumorphicButton(
                    text: l10n.rivalsAddButton,
                    icon: Icons.person_add_alt_1_rounded,
                    accentColor: const Color(0xFF10B981),
                    height: 44,
                    onPressed: widget.onAddFriendTap,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton({
    required int index,
    required String label,
    required int badgeCount,
    required Color badgeColor,
    required ThemeData theme,
    required ColorScheme colorScheme,
  }) {
    final isSelected = _selectedTab == index;

    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: NeuSurface(
        borderRadius: AppRadius.cardRadius,
        depth: isSelected ? NeuDepth.inset : NeuDepth.raised,
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 11.5,
                  color: isSelected
                      ? const Color(0xFF10B981)
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (badgeCount > 0) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 1.5,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF10B981) : badgeColor.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$badgeCount',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFriendsList(
    BuildContext context,
    ScrollController scrollController,
    S l10n,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    if (_friends.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.people_outline_rounded,
                size: 52,
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.friendsEmpty,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.friendsEmptyDesc,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      itemCount: _friends.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final friend = _friends[index];
        final isProcessing = _processingIds.contains(friend.uid);

        return NeuSurface(
          borderRadius: AppRadius.cardRadius,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              FramedProfileAvatar(
                displayName: friend.displayName,
                photoUrl: friend.photoUrl,
                level: friend.level,
                equippedFrameId: friend.equippedFrameId,
                league: friend.league,
                size: 42,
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
                            friend.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (friend.isPrivate) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 13,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Text(
                          l10n.profileLevelLabel(friend.level),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 10.5,
                          ),
                        ),
                        const SizedBox(width: 6),
                        SvgPicture.asset(
                          ProfileUiHelpers.flameSvg,
                          width: 11,
                          height: 11,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${friend.currentStreak}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 10.5,
                          ),
                        ),
                        if (friend.friendCode != null) ...[
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '• ${friend.friendCode!}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.75),
                                fontSize: 10,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (widget.onRemoveFriend != null) ...[
                const SizedBox(width: 8),
                NeumorphicButton(
                  text: l10n.unfriendButton,
                  icon: Icons.person_remove_rounded,
                  height: 34,
                  isPrimary: false,
                  accentColor: const Color(0xFFEF4444),
                  isLoading: isProcessing,
                  onPressed: isProcessing
                      ? null
                      : () => _confirmAndRemoveFriend(context, friend),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildRequestsList(
    BuildContext context,
    ScrollController scrollController,
    List<FriendRequestEntity> activeList,
    bool isIncoming,
    S l10n,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    if (activeList.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isIncoming ? Icons.mark_email_read_rounded : Icons.outbox_rounded,
              size: 48,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.friendRequestsEmpty,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      itemCount: activeList.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final req = activeList[index];
        final name = isIncoming ? req.senderName : req.targetName;
        final code = isIncoming ? req.senderFriendCode : req.targetFriendCode;
        final isProcessing = _processingIds.contains(req.id);

        return NeuSurface(
          borderRadius: AppRadius.cardRadius,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.16),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF10B981),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      code,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (isIncoming) ...[
                const SizedBox(width: 8),
                NeumorphicButton(
                  text: l10n.friendRequestDecline,
                  height: 36,
                  isPrimary: false,
                  isLoading: isProcessing,
                  onPressed: isProcessing
                      ? null
                      : () async {
                          setState(() => _processingIds.add(req.id));
                          await widget.onRespond(req.id, false);
                          if (mounted) {
                            setState(() => _processingIds.remove(req.id));
                          }
                        },
                ),
                const SizedBox(width: 8),
                NeumorphicButton(
                  text: l10n.friendRequestAccept,
                  height: 36,
                  isLoading: isProcessing,
                  onPressed: isProcessing
                      ? null
                      : () async {
                          setState(() => _processingIds.add(req.id));
                          await widget.onRespond(req.id, true);
                          if (mounted) {
                            setState(() => _processingIds.remove(req.id));
                          }
                        },
                ),
              ] else ...[
                const SizedBox(width: 8),
                NeumorphicButton(
                  text: l10n.friendRequestCancel,
                  height: 36,
                  isPrimary: false,
                  isLoading: isProcessing,
                  onPressed: isProcessing
                      ? null
                      : () async {
                          setState(() => _processingIds.add(req.id));
                          await widget.onCancel(req.id);
                          if (mounted) {
                            setState(() => _processingIds.remove(req.id));
                          }
                        },
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
