import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/profile_customization.dart';
import '../../../domain/entities/user_profile_entity.dart';
import '../profile_ui_helpers.dart';

/// Displays selectable competitive titles with unlock indicators.
class CustomizationTitlesSection extends StatelessWidget {
  final UserProfileEntity profile;
  final String selectedTitleId;
  final ValueChanged<String> onSelectTitle;
  final ValueChanged<String> onLockedTap;

  const CustomizationTitlesSection({
    super.key,
    required this.profile,
    required this.selectedTitleId,
    required this.onSelectTitle,
    required this.onLockedTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = S.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.profileTitlesSection,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        ...ProfileCustomization.titles.map((titleSpec) {
          final unlocked = ProfileCustomization.isTitleUnlocked(
            titleSpec.id,
            profile,
          );
          final selected = selectedTitleId == titleSpec.id;
          final meta = ProfileUiHelpers.titleMeta(context, titleSpec.id);

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: NeuSurface(
              depth: selected ? NeuDepth.raised : NeuDepth.inset,
              highlighted: selected,
              accentColor: meta.color,
              onTap: unlocked
                  ? () => onSelectTitle(titleSpec.id)
                  : () => onLockedTap(meta.requirement),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              borderRadius: AppRadius.wellRadius,
              child: Opacity(
                opacity: unlocked ? 1.0 : 0.50,
                child: Row(
                  children: [
                    SvgPicture.asset(meta.svgPath, width: 24, height: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            meta.title,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: unlocked
                                  ? meta.color
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            meta.requirement,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      unlocked
                          ? (selected
                                ? Icons.check_circle_rounded
                                : Icons.circle_outlined)
                          : Icons.lock_outline_rounded,
                      size: 20,
                      color: selected
                          ? meta.color
                          : colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
