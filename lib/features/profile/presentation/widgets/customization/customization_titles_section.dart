import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_pill_toggle.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/profile_customization.dart';
import '../../../domain/entities/user_profile_entity.dart';
import '../profile_ui_helpers.dart';

/// Prestigious horizontal showcase carousel for competitive titles inside a
/// Neumorphic card, with a "View all" modal picker.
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

  List<ProfileTitleSpec> _sortedTitles() {
    final unlocked = <ProfileTitleSpec>[];
    final locked = <ProfileTitleSpec>[];
    for (final spec in ProfileCustomization.titles) {
      if (ProfileCustomization.isTitleUnlocked(spec.id, profile)) {
        if (spec.id == selectedTitleId) {
          unlocked.insert(0, spec);
        } else {
          unlocked.add(spec);
        }
      } else {
        locked.add(spec);
      }
    }
    return [...unlocked, ...locked];
  }

  void _openAllTitlesSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => _TitlesPickerSheet(
        profile: profile,
        initialSelectedId: selectedTitleId,
        onSelectTitle: onSelectTitle,
        onLockedTap: onLockedTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = S.of(context);
    final sorted = _sortedTitles();
    final unlockedCount = ProfileCustomization.titles
        .where((t) => ProfileCustomization.isTitleUnlocked(t.id, profile))
        .length;
    final textScale = MediaQuery.textScalerOf(
      context,
    ).scale(1.0).clamp(1.0, 1.35);

    return SoftCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colorScheme.primary.withValues(alpha: 0.14),
                      ),
                      child: SvgPicture.asset(
                        'assets/svg/badges/badge_weekly_champ.svg',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        l10n.profileTitlesSection,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    NeuChip(
                      label:
                          '$unlockedCount/${ProfileCustomization.titles.length}',
                      color: colorScheme.primary,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () => _openAllTitlesSheet(context),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  l10n.streakViewAll,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 146 * textScale,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              itemCount: sorted.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final titleSpec = sorted[index];
                final unlocked = ProfileCustomization.isTitleUnlocked(
                  titleSpec.id,
                  profile,
                );
                final selected = selectedTitleId == titleSpec.id;
                final meta = ProfileUiHelpers.titleMeta(context, titleSpec.id);

                return SizedBox(
                  width: 152,
                  child: _TitleOptionCard(
                    meta: meta,
                    unlocked: unlocked,
                    selected: selected,
                    onTap: unlocked
                        ? () => onSelectTitle(titleSpec.id)
                        : () => onLockedTap(meta.requirement),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TitleOptionCard extends StatelessWidget {
  final TitleVisualMeta meta;
  final bool unlocked;
  final bool selected;
  final VoidCallback onTap;

  const _TitleOptionCard({
    required this.meta,
    required this.unlocked,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);

    final Color borderColor = selected
        ? meta.color.withValues(alpha: isDark ? 0.88 : 0.75)
        : unlocked
            ? meta.color.withValues(alpha: isDark ? 0.40 : 0.26)
            : meta.color.withValues(alpha: isDark ? 0.18 : 0.12);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.fromLTRB(11, 9, 11, 10),
        decoration: BoxDecoration(
          borderRadius: AppRadius.wellRadius,
          color: unlocked
              ? null
              : ThemeUtils.debossedSurfaceColor(theme.cardColor, isDark),
          gradient: unlocked
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.alphaBlend(
                      meta.color.withValues(
                        alpha: selected
                            ? (isDark ? 0.22 : 0.11)
                            : (isDark ? 0.10 : 0.05),
                      ),
                      theme.cardColor,
                    ),
                    theme.cardColor,
                  ],
                )
              : null,
          border: Border.all(
            color: borderColor,
            width: selected ? 1.8 : 1.1,
          ),
          boxShadow: [
            if (unlocked)
              ...AppShadows.softCard(isDark: isDark)
            else
              ...AppShadows.insetWell(isDark: isDark),
            if (selected)
              ...AppShadows.bloom(
                color: meta.color,
                isDark: isDark,
                blur: 10,
                spread: 0.4,
              ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: meta.color.withValues(alpha: unlocked ? 1.0 : 0.5),
                  ),
                ),
                if (selected)
                  Icon(
                    Icons.check_circle_rounded,
                    size: 17,
                    color: meta.color,
                  )
                else if (unlocked)
                  Icon(
                    Icons.verified_rounded,
                    size: 15,
                    color: meta.color.withValues(alpha: 0.65),
                  )
                else
                  Icon(
                    Icons.lock_rounded,
                    size: 14,
                    color: colorScheme.onSurfaceVariant,
                  ),
              ],
            ),
            SizedBox(
              width: 58,
              height: 58,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          meta.color.withValues(
                            alpha: unlocked
                                ? (isDark ? 0.30 : 0.18)
                                : (isDark ? 0.12 : 0.07),
                          ),
                          AppColors.transparent,
                        ],
                      ),
                    ),
                  ),
                  Opacity(
                    opacity: unlocked ? 1.0 : 0.78,
                    child: SvgPicture.asset(
                      meta.svgPath,
                      width: 46,
                      height: 46,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  meta.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: unlocked
                        ? (selected ? meta.color : colorScheme.onSurface)
                        : colorScheme.onSurface.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  selected ? l10n.currentlySelected : meta.requirement,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    color: selected ? meta.color : colorScheme.onSurfaceVariant,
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

class _TitlesPickerSheet extends StatefulWidget {
  final UserProfileEntity profile;
  final String initialSelectedId;
  final ValueChanged<String> onSelectTitle;
  final ValueChanged<String> onLockedTap;

  const _TitlesPickerSheet({
    required this.profile,
    required this.initialSelectedId,
    required this.onSelectTitle,
    required this.onLockedTap,
  });

  @override
  State<_TitlesPickerSheet> createState() => _TitlesPickerSheetState();
}

class _TitlesPickerSheetState extends State<_TitlesPickerSheet> {
  int _filterIndex = 0;
  late String _selectedId;
  String? _lockedHint;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initialSelectedId;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final textScale = MediaQuery.textScalerOf(
      context,
    ).scale(1.0).clamp(1.0, 1.35);

    final unlockedCount = ProfileCustomization.titles
        .where((t) => ProfileCustomization.isTitleUnlocked(t.id, widget.profile))
        .length;

    final filtered = ProfileCustomization.titles.where((spec) {
      final unlocked = ProfileCustomization.isTitleUnlocked(
        spec.id,
        widget.profile,
      );
      if (_filterIndex == 1) return unlocked;
      if (_filterIndex == 2) return !unlocked;
      return true;
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.48,
      maxChildSize: 0.94,
      expand: false,
      builder: (_, controller) => Container(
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
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  borderRadius: AppRadius.pillRadius,
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              l10n.profileTitlesSection,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          NeuChip(
                            label:
                                '$unlockedCount/${ProfileCustomization.titles.length}',
                            color: colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: NeumorphicPillToggle(
                  isExpanded: true,
                  height: 34,
                  options: [
                    l10n.badgesFilterAll,
                    l10n.badgeUnlockedStatus,
                    l10n.badgeLockedStatus,
                  ],
                  selectedIndex: _filterIndex,
                  onSelect: (index) => setState(() => _filterIndex = index),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  controller: controller,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 146 * textScale,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final spec = filtered[index];
                    final unlocked = ProfileCustomization.isTitleUnlocked(
                      spec.id,
                      widget.profile,
                    );
                    final meta = ProfileUiHelpers.titleMeta(context, spec.id);
                    return _TitleOptionCard(
                      meta: meta,
                      unlocked: unlocked,
                      selected: _selectedId == spec.id,
                      onTap: unlocked
                          ? () {
                              setState(() => _selectedId = spec.id);
                              widget.onSelectTitle(spec.id);
                              Navigator.of(context).pop();
                            }
                          : () {
                              setState(
                                () => _lockedHint = l10n.profileLockedItemHint(
                                  meta.requirement,
                                ),
                              );
                              widget.onLockedTap(meta.requirement);
                            },
                    );
                  },
                ),
              ),
              if (_lockedHint != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.wellRadius,
                      color: colorScheme.primary.withValues(alpha: 0.12),
                    ),
                    child: Text(
                      _lockedHint!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
