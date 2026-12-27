import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_pill_toggle.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/badge_entity.dart';
import '../../../domain/entities/profile_customization.dart';
import '../../../domain/entities/user_profile_entity.dart';
import '../profile_ui_helpers.dart';
import 'frames_gallery/auto_frame_banner_card.dart';
import 'frames_gallery/frame_treasure_inspect_dialog.dart';
import 'frames_gallery/rarity_tier_header.dart';
import 'frames_gallery/treasure_frame_card.dart';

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
      builder: (dialogContext) => FrameTreasureInspectDialog(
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
    final textScale =
        MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.35);

    final highestAutoFrame =
        ProfileCustomization.highestUnlockedFrameForProfile(widget.profile);
    final filtered = _framesForFilter();
    final unlockedCount = ProfileCustomization.avatarFrames
        .where(
          (f) => ProfileCustomization.isFrameUnlockedForProfile(
            f.id,
            widget.profile,
          ),
        )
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
                          child: AutoFrameBannerCard(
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
                          child: RarityTierHeader(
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
                              final unlocked = ProfileCustomization
                                  .isFrameUnlockedForProfile(
                                frame.id,
                                widget.profile,
                              );
                              final reqLabel =
                                  ProfileUiHelpers.frameUnlockRequirementLabel(
                                context,
                                frame,
                              );
                              final progressData = ProfileCustomization
                                  .frameProgressForProfile(
                                frame.id,
                                widget.profile,
                              );
                              return TreasureFrameCard(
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
