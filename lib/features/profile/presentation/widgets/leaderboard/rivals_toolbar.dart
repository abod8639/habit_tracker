import 'package:flutter/services.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Action toolbar shown on the Rivals tab of [LeaderboardSectionCard] with
/// accessible touch targets and tactile press animations.
class RivalsToolbar extends StatelessWidget {
  final String? friendCode;
  final bool isGuest;
  final int pendingRequestsCount;
  final int friendsCount;
  final VoidCallback? onRequestsTap;
  final VoidCallback? onAddRivalTap;

  const RivalsToolbar({
    super.key,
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
          _ToolbarActionPill(
            label: l10n.profileFriendCodeLabel(friendCode!),
            icon: Icons.copy_rounded,
            color: colorScheme.primary,
            depth: NeuDepth.inset,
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
          ),
        if (onRequestsTap != null)
          _ToolbarActionPill(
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
            onTap: onRequestsTap!,
          ),
        if (onAddRivalTap != null)
          _ToolbarActionPill(
            label: l10n.rivalsAddButton,
            icon: Icons.person_add_alt_1_rounded,
            color: const Color(0xFF10B981),
            depth: NeuDepth.raised,
            onTap: onAddRivalTap!,
          ),
      ],
    );
  }
}

class _ToolbarActionPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final NeuDepth depth;
  final VoidCallback onTap;

  const _ToolbarActionPill({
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
