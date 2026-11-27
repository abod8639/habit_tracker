import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_pill_toggle.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/profile_customization.dart';
import '../../../domain/entities/user_profile_entity.dart';
import '../../helpers/profile_customization_visuals.dart';
import '../profile_ui_helpers.dart';

/// Filterable compact horizontal carousel for avatar frames with a "View all"
/// modal picker so the customization sheet stays uncluttered.
class CustomizationFramesSection extends StatelessWidget {
  final UserProfileEntity profile;
  final String? selectedFrameId;
  final int filterIndex;
  final ValueChanged<int> onFilterChanged;
  final ValueChanged<String?> onSelectFrame;
  final ValueChanged<String> onLockedTap;

  const CustomizationFramesSection({
    super.key,
    required this.profile,
    required this.selectedFrameId,
    required this.filterIndex,
    required this.onFilterChanged,
    required this.onSelectFrame,
    required this.onLockedTap,
  });

  List<AvatarFrameSpec> _filteredAndSortedFrames() {
    final unlocked = <AvatarFrameSpec>[];
    final locked = <AvatarFrameSpec>[];
    for (final frame in ProfileCustomization.avatarFrames) {
      if (filterIndex == 1 && frame.isAchievementFrame) continue;
      if (filterIndex == 2 && !frame.isAchievementFrame) continue;
      if (ProfileCustomization.isFrameUnlockedForProfile(frame.id, profile)) {
        if (frame.id == selectedFrameId) {
          unlocked.insert(0, frame);
        } else {
          unlocked.add(frame);
        }
      } else {
        locked.add(frame);
      }
    }
    return [...unlocked, ...locked];
  }

  void _openAllFramesSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => _FramesPickerSheet(
        profile: profile,
        initialSelectedId: selectedFrameId,
        onSelectFrame: onSelectFrame,
        onLockedTap: onLockedTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = S.of(context);
    final highestAutoFrame = ProfileCustomization.highestUnlockedFrameForProfile(
      profile,
    );
    final frames = _filteredAndSortedFrames();
    final showAutoChip = filterIndex == 0;
    final totalCount = frames.length + (showAutoChip ? 1 : 0);
    final unlockedCount = ProfileCustomization.avatarFrames
        .where((f) => ProfileCustomization.isFrameUnlockedForProfile(f.id, profile))
        .length;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.35);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      l10n.profileFramesSection,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  NeuChip(
                    label: '$unlockedCount/${ProfileCustomization.avatarFrames.length}',
                    color: colorScheme.primary,
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => _openAllFramesSheet(context),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
        const SizedBox(height: 8),
        NeumorphicPillToggle(
          options: [
            l10n.profileFramesFilterAll,
            l10n.profileFramesFilterLevel,
            l10n.profileFramesFilterAchievements,
          ],
          selectedIndex: filterIndex,
          onSelect: onFilterChanged,
          isExpanded: true,
          height: 34,
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 82 * textScale,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 2),
            itemCount: totalCount,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              if (showAutoChip && index == 0) {
                return _AutoFrameChip(
                  highestAutoFrame: highestAutoFrame,
                  selected: selectedFrameId == null,
                  primaryColor: colorScheme.primary,
                  onTap: () => onSelectFrame(null),
                );
              }
              final frame = frames[showAutoChip ? index - 1 : index];
              final unlocked = ProfileCustomization.isFrameUnlockedForProfile(
                frame.id,
                profile,
              );
              final reqLabel = ProfileUiHelpers.frameUnlockRequirementLabel(
                context,
                frame,
              );
              final progressData = ProfileCustomization.frameProgressForProfile(
                frame.id,
                profile,
              );
              return _FrameOptionChip(
                frame: frame,
                unlocked: unlocked,
                selected: selectedFrameId == frame.id,
                requirementLabel: reqLabel,
                progressData: progressData,
                onTap: unlocked
                    ? () => onSelectFrame(frame.id)
                    : () => onLockedTap(reqLabel),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FramesPickerSheet extends StatefulWidget {
  final UserProfileEntity profile;
  final String? initialSelectedId;
  final ValueChanged<String?> onSelectFrame;
  final ValueChanged<String> onLockedTap;

  const _FramesPickerSheet({
    required this.profile,
    required this.initialSelectedId,
    required this.onSelectFrame,
    required this.onLockedTap,
  });

  @override
  State<_FramesPickerSheet> createState() => _FramesPickerSheetState();
}

class _FramesPickerSheetState extends State<_FramesPickerSheet> {
  int _filterIndex = 0;
  late String? _selectedId;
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
    final highestAutoFrame = ProfileCustomization.highestUnlockedFrameForProfile(
      widget.profile,
    );

    final filtered = ProfileCustomization.avatarFrames.where((frame) {
      if (_filterIndex == 1) return !frame.isAchievementFrame;
      if (_filterIndex == 2) return frame.isAchievementFrame;
      return true;
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.74,
      minChildSize: 0.45,
      maxChildSize: 0.92,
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
                      child: Text(
                        l10n.profileFramesSection,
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: NeumorphicPillToggle(
                  options: [
                    l10n.profileFramesFilterAll,
                    l10n.profileFramesFilterLevel,
                    l10n.profileFramesFilterAchievements,
                  ],
                  selectedIndex: _filterIndex,
                  onSelect: (index) => setState(() => _filterIndex = index),
                  isExpanded: true,
                  height: 34,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  controller: controller,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      if (_filterIndex == 0)
                        _AutoFrameChip(
                          highestAutoFrame: highestAutoFrame,
                          selected: _selectedId == null,
                          primaryColor: colorScheme.primary,
                          onTap: () {
                            setState(() => _selectedId = null);
                            widget.onSelectFrame(null);
                            Navigator.of(context).pop();
                          },
                        ),
                      ...filtered.map((frame) {
                        final unlocked =
                            ProfileCustomization.isFrameUnlockedForProfile(
                              frame.id,
                              widget.profile,
                            );
                        final reqLabel =
                            ProfileUiHelpers.frameUnlockRequirementLabel(
                              context,
                              frame,
                            );
                        final progressData =
                            ProfileCustomization.frameProgressForProfile(
                              frame.id,
                              widget.profile,
                            );
                        return _FrameOptionChip(
                          frame: frame,
                          unlocked: unlocked,
                          selected: _selectedId == frame.id,
                          requirementLabel: reqLabel,
                          progressData: progressData,
                          onTap: unlocked
                              ? () {
                                  setState(() => _selectedId = frame.id);
                                  widget.onSelectFrame(frame.id);
                                  Navigator.of(context).pop();
                                }
                              : () {
                                  setState(
                                    () => _lockedHint = l10n
                                        .profileLockedItemHint(reqLabel),
                                  );
                                  widget.onLockedTap(reqLabel);
                                },
                        );
                      }),
                    ],
                  ),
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

class _AutoFrameChip extends StatelessWidget {
  final AvatarFrameSpec highestAutoFrame;
  final bool selected;
  final Color primaryColor;
  final VoidCallback onTap;

  const _AutoFrameChip({
    required this.highestAutoFrame,
    required this.selected,
    required this.primaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = S.of(context);

    return NeuSurface(
      depth: selected ? NeuDepth.raised : NeuDepth.inset,
      highlighted: selected,
      accentColor: primaryColor,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      borderRadius: AppRadius.wellRadius,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _FramePreviewThumb(
            svgPath: highestAutoFrame.svgPath,
            glowColor: primaryColor,
            isUnlocked: true,
            showAutoBadge: true,
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.profileFrameAutoLabel,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                ProfileUiHelpers.frameLabel(context, highestAutoFrame.id),
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FrameOptionChip extends StatelessWidget {
  final AvatarFrameSpec frame;
  final bool unlocked;
  final bool selected;
  final String requirementLabel;
  final ({int current, int target, double progress}) progressData;
  final VoidCallback onTap;

  const _FrameOptionChip({
    required this.frame,
    required this.unlocked,
    required this.selected,
    required this.requirementLabel,
    required this.progressData,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final rarityColor = ProfileUiHelpers.rarityColor(frame.rarity);
    final glowColor = ProfileCustomizationVisuals.frameGlowColor(frame.id);

    return NeuSurface(
      depth: selected ? NeuDepth.raised : NeuDepth.inset,
      highlighted: selected,
      accentColor: glowColor,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      borderRadius: AppRadius.wellRadius,
      child: Opacity(
        opacity: unlocked ? 1.0 : 0.62,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _FramePreviewThumb(
              svgPath: frame.svgPath,
              glowColor: glowColor,
              isUnlocked: unlocked,
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 165),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          ProfileUiHelpers.frameLabel(context, frame.id),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: rarityColor,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    requirementLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (!unlocked && progressData.target > 1) ...[
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 110,
                      child: NeumorphicProgressBar(
                        value: progressData.progress,
                        height: 4,
                        accentColor: rarityColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FramePreviewThumb extends StatelessWidget {
  final String svgPath;
  final Color glowColor;
  final bool isUnlocked;
  final bool showAutoBadge;

  const _FramePreviewThumb({
    required this.svgPath,
    required this.glowColor,
    required this.isUnlocked,
    this.showAutoBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SizedBox(
      width:  34,
      height: 34,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width:  23,
            height: 23,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark
                  ? AppColors.darkFrameBase
                  : ThemeUtils.debossedSurfaceColor(theme.cardColor, isDark),
            ),
          ),
          SvgPicture.asset(svgPath, width: 40, height: 40),
          if (!isUnlocked)
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.darkScrim(0.55),
              ),
              child: const Icon(
                Icons.lock_rounded,
                size: 11,
                color: AppColors.onAccentLight,
              ),
            )
          else if (showAutoBadge)
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: Container(
                width: 13,
                height: 13,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: glowColor,
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  size: 8.5,
                  color: AppColors.onAccentLight,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
