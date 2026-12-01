import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/neumorphic_pill_toggle.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/badge_entity.dart';
import '../../../domain/entities/profile_customization.dart';
import '../../../domain/entities/user_profile_entity.dart';
import '../../helpers/profile_customization_visuals.dart';
import '../profile_ui_helpers.dart';

/// Luxury museum-style treasure vault sheet showcasing every avatar frame at
/// generous scale, grouped by rarity tier with radial auras, full avatar
/// previews, and an interactive close-up inspection dialog.
class FramesTreasureGallerySheet extends StatefulWidget {
  final UserProfileEntity profile;
  final String? initialSelectedId;
  final int initialFilterIndex;
  final ValueChanged<String?> onSelectFrame;
  final ValueChanged<String> onLockedTap;

  const FramesTreasureGallerySheet({
    super.key,
    required this.profile,
    required this.initialSelectedId,
    this.initialFilterIndex = 0,
    required this.onSelectFrame,
    required this.onLockedTap,
  });

  static Future<void> show(
    BuildContext context, {
    required UserProfileEntity profile,
    required String? initialSelectedId,
    int initialFilterIndex = 0,
    required ValueChanged<String?> onSelectFrame,
    required ValueChanged<String> onLockedTap,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => FramesTreasureGallerySheet(
        profile: profile,
        initialSelectedId: initialSelectedId,
        initialFilterIndex: initialFilterIndex,
        onSelectFrame: onSelectFrame,
        onLockedTap: onLockedTap,
      ),
    );
  }

  @override
  State<FramesTreasureGallerySheet> createState() =>
      _FramesTreasureGallerySheetState();
}

class _FramesTreasureGallerySheetState extends State<FramesTreasureGallerySheet>
    with SingleTickerProviderStateMixin {
  static const List<BadgeRarity> _rarityOrder = [
    BadgeRarity.legendary,
    BadgeRarity.epic,
    BadgeRarity.rare,
    BadgeRarity.common,
  ];

  late int _filterIndex;
  late String? _selectedId;
  late final AnimationController _auraController;

  @override
  void initState() {
    super.initState();
    _filterIndex = widget.initialFilterIndex;
    _selectedId = widget.initialSelectedId;
    _auraController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _auraController.dispose();
    super.dispose();
  }

  List<AvatarFrameSpec> _framesForFilter() {
    return ProfileCustomization.avatarFrames.where((frame) {
      if (_filterIndex == 1) return !frame.isAchievementFrame;
      if (_filterIndex == 2) return frame.isAchievementFrame;
      return true;
    }).toList();
  }

  void _applyFrameAndClose(String? frameId) {
    setState(() => _selectedId = frameId);
    widget.onSelectFrame(frameId);
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _openFrameInspectDialog(
    AvatarFrameSpec frame, {
    required bool unlocked,
    required String requirementLabel,
    required ({int current, int target, double progress}) progressData,
  }) {
    if (!unlocked) {
      widget.onLockedTap(requirementLabel);
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) => _FrameTreasureInspectDialog(
        profile: widget.profile,
        frame: frame,
        unlocked: unlocked,
        selected: _selectedId == frame.id,
        requirementLabel: requirementLabel,
        progressData: progressData,
        auraAnimation: _auraController,
        onApply: () {
          Navigator.of(dialogContext).pop();
          _applyFrameAndClose(frame.id);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.35);

    final highestAutoFrame =
        ProfileCustomization.highestUnlockedFrameForProfile(widget.profile);
    final filtered = _framesForFilter();
    final unlockedCount = ProfileCustomization.avatarFrames
        .where((f) => ProfileCustomization.isFrameUnlockedForProfile(f.id, widget.profile))
        .length;

    final groupedByRarity = <BadgeRarity, List<AvatarFrameSpec>>{};
    for (final rarity in _rarityOrder) {
      final items = filtered.where((f) => f.rarity == rarity).toList();
      if (items.isNotEmpty) {
        // Show unlocked treasures first inside each rarity tier, preserving tierOrder.
        items.sort((a, b) {
          final aUnlocked = ProfileCustomization.isFrameUnlockedForProfile(
            a.id,
            widget.profile,
          );
          final bUnlocked = ProfileCustomization.isFrameUnlockedForProfile(
            b.id,
            widget.profile,
          );
          if (aUnlocked != bUnlocked) return aUnlocked ? -1 : 1;
          return b.tierOrder.compareTo(a.tierOrder);
        });
        groupedByRarity[rarity] = items;
      }
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.84,
      minChildSize: 0.50,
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
                              l10n.profileFramesSection,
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
                                '$unlockedCount/${ProfileCustomization.avatarFrames.length}',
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
              const SizedBox(height: 10),
              Expanded(
                child: CustomScrollView(
                  controller: controller,
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    if (_filterIndex == 0)
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
                        sliver: SliverToBoxAdapter(
                          child: _AutoFrameBannerCard(
                            profile: widget.profile,
                            highestAutoFrame: highestAutoFrame,
                            selected: _selectedId == null,
                            onTap: () => _applyFrameAndClose(null),
                          ),
                        ),
                      ),
                    for (final entry in groupedByRarity.entries) ...[
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                        sliver: SliverToBoxAdapter(
                          child: _RarityTierHeader(
                            rarity: entry.key,
                            frames: entry.value,
                            profile: widget.profile,
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverGrid(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final frame = entry.value[index];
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
                              return _TreasureFrameCard(
                                profile: widget.profile,
                                frame: frame,
                                unlocked: unlocked,
                                selected: _selectedId == frame.id,
                                requirementLabel: reqLabel,
                                progressData: progressData,
                                auraAnimation: _auraController,
                                onTap: unlocked
                                    ? () => _applyFrameAndClose(frame.id)
                                    : () => _openFrameInspectDialog(
                                          frame,
                                          unlocked: false,
                                          requirementLabel: reqLabel,
                                          progressData: progressData,
                                        ),
                                onInspect: () => _openFrameInspectDialog(
                                  frame,
                                  unlocked: unlocked,
                                  requirementLabel: reqLabel,
                                  progressData: progressData,
                                ),
                              );
                            },
                            childCount: entry.value.length,
                          ),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 14,
                            mainAxisExtent: 192 + (50 * textScale),
                          ),
                        ),
                      ),
                    ],
                    const SliverToBoxAdapter(child: SizedBox(height: 28)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AutoFrameBannerCard extends StatefulWidget {
  final UserProfileEntity profile;
  final AvatarFrameSpec highestAutoFrame;
  final bool selected;
  final VoidCallback onTap;

  const _AutoFrameBannerCard({
    required this.profile,
    required this.highestAutoFrame,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_AutoFrameBannerCard> createState() => _AutoFrameBannerCardState();
}

class _AutoFrameBannerCardState extends State<_AutoFrameBannerCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final primary = colorScheme.primary;
    final rarityColor = ProfileUiHelpers.rarityColor(widget.highestAutoFrame.rarity);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardRadius,
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                primary.withValues(
                  alpha: widget.selected
                      ? (isDark ? 0.18 : 0.11)
                      : (isDark ? 0.08 : 0.04),
                ),
                theme.cardColor,
              ],
            ),
            border: Border.all(
              color: widget.selected
                  ? primary.withValues(alpha: isDark ? 0.75 : 0.60)
                  : ThemeUtils.subtleBorderColor(isDark),
              width: widget.selected ? 1.8 : 1.0,
            ),
            boxShadow: [
              ...AppShadows.softCard(isDark: isDark),
              if (widget.selected)
                ...AppShadows.bloom(
                  color: primary,
                  isDark: isDark,
                  blur: 10,
                  spread: 0.4,
                ),
            ],
          ),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 66,
                    height: 66,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          primary.withValues(alpha: isDark ? 0.28 : 0.18),
                          AppColors.transparent,
                        ],
                      ),
                    ),
                  ),
                  FramedProfileAvatar(
                    displayName: widget.profile.displayName,
                    photoUrl: widget.profile.photoUrl,
                    level: widget.profile.level,
                    equippedFrameId: widget.highestAutoFrame.id,
                    league: widget.profile.league,
                    size: 52,
                    showLeagueCrest: false,
                  ),
                  PositionedDirectional(
                    end: -2,
                    bottom: -2,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: primary,
                        border: Border.all(
                          color: theme.cardColor,
                          width: 1.5,
                        ),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        size: 11,
                        color: AppColors.onAccentLight,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            l10n.profileFrameAutoLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            ProfileUiHelpers.frameLabel(
                              context,
                              widget.highestAutoFrame.id,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: rarityColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (widget.selected)
                Icon(
                  Icons.check_circle_rounded,
                  color: primary,
                  size: 24,
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.pillRadius,
                    color: primary.withValues(alpha: isDark ? 0.18 : 0.10),
                  ),
                  child: Text(
                    l10n.tapToApply,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: primary,
                      fontWeight: FontWeight.bold,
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

class _RarityTierHeader extends StatelessWidget {
  final BadgeRarity rarity;
  final List<AvatarFrameSpec> frames;
  final UserProfileEntity profile;

  const _RarityTierHeader({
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
        .where((f) => ProfileCustomization.isFrameUnlockedForProfile(f.id, profile))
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

class _TreasureFrameCard extends StatefulWidget {
  final UserProfileEntity profile;
  final AvatarFrameSpec frame;
  final bool unlocked;
  final bool selected;
  final String requirementLabel;
  final ({int current, int target, double progress}) progressData;
  final Animation<double> auraAnimation;
  final VoidCallback onTap;
  final VoidCallback onInspect;

  const _TreasureFrameCard({
    required this.profile,
    required this.frame,
    required this.unlocked,
    required this.selected,
    required this.requirementLabel,
    required this.progressData,
    required this.auraAnimation,
    required this.onTap,
    required this.onInspect,
  });

  @override
  State<_TreasureFrameCard> createState() => _TreasureFrameCardState();
}

class _TreasureFrameCardState extends State<_TreasureFrameCard> {
  bool _isPressed = false;

  bool get _hasLivingAura =>
      widget.selected ||
      (widget.unlocked &&
          (widget.frame.rarity == BadgeRarity.legendary ||
              widget.frame.rarity == BadgeRarity.epic));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final rarityColor = ProfileUiHelpers.rarityColor(widget.frame.rarity);
    final glowColor = ProfileCustomizationVisuals.frameGlowColor(widget.frame.id);
    final gradientColors =
        ProfileCustomizationVisuals.frameGradientColors(widget.frame.id);
    final secondaryColor =
        gradientColors.length > 1 ? gradientColors[1] : glowColor;

    final Color borderColor;
    final double borderWidth;
    if (widget.selected) {
      borderColor = glowColor.withValues(alpha: isDark ? 0.90 : 0.78);
      borderWidth = 2.0;
    } else if (widget.unlocked) {
      borderColor = rarityColor.withValues(alpha: isDark ? 0.42 : 0.28);
      borderWidth = 1.2;
    } else {
      borderColor = rarityColor.withValues(alpha: isDark ? 0.20 : 0.14);
      borderWidth = 1.0;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      onLongPress: widget.onInspect,
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.fromLTRB(11, 10, 11, 11),
          decoration: BoxDecoration(
            borderRadius: AppRadius.cardRadius,
            color: widget.unlocked
                ? null
                : ThemeUtils.debossedSurfaceColor(theme.cardColor, isDark),
            gradient: widget.unlocked
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.alphaBlend(
                        glowColor.withValues(
                          alpha: widget.selected
                              ? (isDark ? 0.18 : 0.10)
                              : (isDark ? 0.10 : 0.05),
                        ),
                        theme.cardColor,
                      ),
                      theme.cardColor,
                    ],
                  )
                : LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.alphaBlend(
                        rarityColor.withValues(alpha: isDark ? 0.06 : 0.03),
                        ThemeUtils.debossedSurfaceColor(theme.cardColor, isDark),
                      ),
                      ThemeUtils.debossedSurfaceColor(theme.cardColor, isDark),
                    ],
                  ),
            border: Border.all(color: borderColor, width: borderWidth),
            boxShadow: [
              if (widget.unlocked)
                ...AppShadows.softCard(isDark: isDark)
              else
                ...AppShadows.insetWell(isDark: isDark),
              if (widget.selected)
                ...AppShadows.bloom(
                  color: glowColor,
                  isDark: isDark,
                  blur: 14,
                  spread: 0.6,
                ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.pillRadius,
                        color: rarityColor.withValues(
                          alpha: widget.unlocked
                              ? (isDark ? 0.20 : 0.12)
                              : (isDark ? 0.12 : 0.07),
                        ),
                        border: Border.all(
                          color: rarityColor.withValues(
                            alpha: widget.unlocked ? 0.42 : 0.20,
                          ),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: rarityColor,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              ProfileUiHelpers.rarityLabel(
                                context,
                                widget.frame.rarity,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: widget.unlocked
                                    ? rarityColor
                                    : rarityColor.withValues(alpha: 0.82),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  if (widget.selected)
                    Icon(
                      Icons.check_circle_rounded,
                      size: 19,
                      color: glowColor,
                    )
                  else if (widget.unlocked)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onInspect,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colorScheme.onSurface.withValues(
                            alpha: isDark ? 0.08 : 0.05,
                          ),
                        ),
                        child: Icon(
                          Icons.zoom_in_rounded,
                          size: 14,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colorScheme.onSurface.withValues(
                          alpha: isDark ? 0.10 : 0.06,
                        ),
                      ),
                      child: Icon(
                        Icons.lock_rounded,
                        size: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 96,
                height: 96,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (_hasLivingAura)
                      AnimatedBuilder(
                        animation: widget.auraAnimation,
                        builder: (_, _) {
                          final pulse = widget.auraAnimation.value;
                          final scale = 0.94 + (pulse * 0.10);
                          final alphaBoost = pulse * 0.10;
                          return Transform.scale(
                            scale: scale,
                            child: _RadialTreasureHalo(
                              primaryColor: glowColor,
                              secondaryColor: secondaryColor,
                              alpha: (isDark ? 0.34 : 0.22) + alphaBoost,
                              size: 96,
                            ),
                          );
                        },
                      )
                    else
                      _RadialTreasureHalo(
                        primaryColor: glowColor,
                        secondaryColor: secondaryColor,
                        alpha: widget.unlocked
                            ? (isDark ? 0.24 : 0.15)
                            : (isDark ? 0.14 : 0.09),
                        size: 92,
                      ),
                    Opacity(
                      opacity: widget.unlocked ? 1.0 : 0.90,
                      child: FramedProfileAvatar(
                        displayName: widget.profile.displayName,
                        photoUrl: widget.profile.photoUrl,
                        level: widget.profile.level,
                        equippedFrameId: widget.frame.id,
                        league: widget.profile.league,
                        size: 70,
                        showLeagueCrest: false,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    ProfileUiHelpers.frameLabel(context, widget.frame.id),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      height: 1.15,
                      color: widget.unlocked
                          ? colorScheme.onSurface
                          : colorScheme.onSurface.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.selected
                        ? l10n.currentlySelected
                        : widget.requirementLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10.5,
                      fontWeight: widget.selected
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: widget.selected
                          ? glowColor
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (!widget.unlocked && widget.progressData.target > 1) ...[
                    const SizedBox(height: 6),
                    NeumorphicProgressBar(
                      value: widget.progressData.progress,
                      height: 4.5,
                      accentColor: rarityColor,
                    ),
                  ] else ...[
                    const SizedBox(height: 2),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadialTreasureHalo extends StatelessWidget {
  final Color primaryColor;
  final Color secondaryColor;
  final double alpha;
  final double size;

  const _RadialTreasureHalo({
    required this.primaryColor,
    required this.secondaryColor,
    required this.alpha,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            primaryColor.withValues(alpha: alpha.clamp(0.0, 1.0)),
            secondaryColor.withValues(alpha: (alpha * 0.45).clamp(0.0, 1.0)),
            AppColors.transparent,
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
    );
  }
}

class _FrameTreasureInspectDialog extends StatelessWidget {
  final UserProfileEntity profile;
  final AvatarFrameSpec frame;
  final bool unlocked;
  final bool selected;
  final String requirementLabel;
  final ({int current, int target, double progress}) progressData;
  final Animation<double> auraAnimation;
  final VoidCallback onApply;

  const _FrameTreasureInspectDialog({
    required this.profile,
    required this.frame,
    required this.unlocked,
    required this.selected,
    required this.requirementLabel,
    required this.progressData,
    required this.auraAnimation,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final rarityColor = ProfileUiHelpers.rarityColor(frame.rarity);
    final rarityLabel = ProfileUiHelpers.rarityLabel(context, frame.rarity);
    final glowColor = ProfileCustomizationVisuals.frameGlowColor(frame.id);
    final gradientColors =
        ProfileCustomizationVisuals.frameGradientColors(frame.id);
    final secondaryColor =
        gradientColors.length > 1 ? gradientColors[1] : glowColor;

    return Dialog(
      backgroundColor: AppColors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 360),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: AppRadius.dialogRadius,
          gradient: ThemeUtils.softGradient(
            baseColor: theme.cardColor,
            isDark: isDark,
          ),
          border: Border.all(
            color: rarityColor.withValues(alpha: isDark ? 0.55 : 0.38),
            width: 1.5,
          ),
          boxShadow: [
            ...AppShadows.softCard(isDark: isDark),
            ...AppShadows.bloom(
              color: glowColor,
              isDark: isDark,
              blur: 18,
              spread: 0.6,
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 154,
                height: 154,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: auraAnimation,
                      builder: (_, _) {
                        final pulse = auraAnimation.value;
                        return Transform.scale(
                          scale: 0.94 + (pulse * 0.10),
                          child: _RadialTreasureHalo(
                            primaryColor: glowColor,
                            secondaryColor: secondaryColor,
                            alpha: (isDark ? 0.40 : 0.26) + (pulse * 0.12),
                            size: 154,
                          ),
                        );
                      },
                    ),
                    FramedProfileAvatar(
                      displayName: profile.displayName,
                      photoUrl: profile.photoUrl,
                      level: profile.level,
                      equippedFrameId: frame.id,
                      league: profile.league,
                      size: 108,
                      showLeagueCrest: false,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                ProfileUiHelpers.frameLabel(context, frame.id),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  NeuChip(label: rarityLabel, color: rarityColor),
                  NeuChip(
                    label: unlocked
                        ? l10n.badgeUnlockedStatus
                        : l10n.badgeLockedStatus,
                    icon: unlocked
                        ? Icons.verified_rounded
                        : Icons.lock_rounded,
                    color: unlocked
                        ? context.appColors.success
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              NeuSurface(
                depth: NeuDepth.inset,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                borderRadius: AppRadius.wellRadius,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.profileLockedItemHint(requirementLabel),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    if (progressData.target > 1) ...[
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${progressData.current} / ${progressData.target}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: rarityColor,
                            ),
                          ),
                          Text(
                            '${(progressData.progress * 100).round()}%',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: rarityColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      NeumorphicProgressBar(
                        value: progressData.progress,
                        height: 8,
                        accentColor: rarityColor,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (unlocked && !selected) ...[
                NeumorphicButton(
                  text: l10n.tapToApply,
                  accentColor: glowColor,
                  height: 46,
                  onPressed: onApply,
                ),
                const SizedBox(height: 8),
              ] else if (unlocked && selected) ...[
                NeuChip(
                  label: l10n.currentlySelected,
                  icon: Icons.check_circle_rounded,
                  color: glowColor,
                ),
                const SizedBox(height: 8),
              ],
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.close),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
