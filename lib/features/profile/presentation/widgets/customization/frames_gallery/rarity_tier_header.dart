import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/badge_entity.dart';
import '../../../../domain/entities/profile_customization.dart';
import '../../../../domain/entities/user_profile_entity.dart';
import '../../profile_ui_helpers.dart';

class RarityTierHeader extends StatelessWidget {
  final BadgeRarity rarity;
  final List<AvatarFrameSpec> frames;
  final UserProfileEntity profile;

  const RarityTierHeader({
    super.key,
    required this.rarity,
    required this.frames,
    required this.profile,
  });

  static IconData _iconForRarity(BadgeRarity rarity) {
    switch (rarity) {
      case BadgeRarity.legendary:
        return Icons.auto_awesome_rounded;
      case BadgeRarity.epic:
        return Icons.diamond_rounded;
      case BadgeRarity.rare:
        return Icons.star_rounded;
      case BadgeRarity.common:
        return Icons.shield_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final rarityColor = ProfileUiHelpers.rarityColor(rarity);
    final rarityLabel = ProfileUiHelpers.rarityLabel(context, rarity);
    final unlockedCount = frames
        .where(
          (f) => ProfileCustomization.isFrameUnlockedForProfile(f.id, profile),
        )
        .length;

    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: rarityColor.withValues(alpha: isDark ? 0.22 : 0.14),
            border: Border.all(
              color: rarityColor.withValues(alpha: 0.45),
              width: 1.0,
            ),
          ),
          child: Icon(
            _iconForRarity(rarity),
            size: 13,
            color: rarityColor,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          rarityLabel,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: rarityColor,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            height: 1.2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: [
                  rarityColor.withValues(alpha: 0.45),
                  rarityColor.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$unlockedCount/${frames.length}',
          style: theme.textTheme.labelSmall?.copyWith(
            color: rarityColor.withValues(alpha: 0.90),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
