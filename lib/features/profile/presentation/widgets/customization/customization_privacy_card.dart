import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_switch.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Displays the account visibility card (interactive switch for signed-in
/// users, informational note for guests).
class CustomizationPrivacyCard extends StatelessWidget {
  final bool isGuest;
  final bool isPrivate;
  final ValueChanged<bool> onChanged;

  const CustomizationPrivacyCard({
    super.key,
    required this.isGuest,
    required this.isPrivate,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = S.of(context);

    if (isGuest) {
      return NeuSurface(
        depth: NeuDepth.inset,
        borderRadius: AppRadius.cardRadius,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            _PrivacyIconBadge(
              icon: Icons.public_rounded,
              color: colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.profilePrivacyTitle,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.profileGuestPrivacyNote,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final appColors = context.appColors;
    final Color statusColor = isPrivate ? appColors.warning : appColors.success;

    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          _PrivacyIconBadge(
            icon: isPrivate ? Icons.lock_rounded : Icons.public_rounded,
            color: statusColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPrivate
                      ? l10n.profilePrivateAccount
                      : l10n.profilePublicAccount,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isPrivate
                      ? l10n.profilePrivateAccountDesc
                      : l10n.profilePublicAccountDesc,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          NeumorphicSwitch(
            value: isPrivate,
            activeColor: appColors.warning,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _PrivacyIconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _PrivacyIconBadge({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.16),
        border: Border.all(
          color: color.withValues(alpha: 0.32),
          width: 1.0,
        ),
      ),
      child: Icon(icon, color: color, size: 19),
    );
  }
}
