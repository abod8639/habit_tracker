import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/neumorphic_input.dart';
import 'package:habit_tracker/core/components/neumorphic_pill_toggle.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/components/neumorphic_switch.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/profile_customization.dart';
import '../../domain/entities/user_profile_entity.dart';
import 'profile_ui_helpers.dart';

class ProfileCustomizationSheet extends StatefulWidget {
  final UserProfileEntity profile;
  final Future<bool> Function({
    String? displayName,
    String? bio,
    String? equippedTitleId,
    String? equippedFrameId,
    bool resetFrameToAuto,
    List<String>? pinnedBadgeIds,
    bool? isPrivate,
  })
  onSave;

  const ProfileCustomizationSheet({
    super.key,
    required this.profile,
    required this.onSave,
  });

  static Future<bool?> show(
    BuildContext context, {
    required UserProfileEntity profile,
    required Future<bool> Function({
      String? displayName,
      String? bio,
      String? equippedTitleId,
      String? equippedFrameId,
      bool resetFrameToAuto,
      List<String>? pinnedBadgeIds,
      bool? isPrivate,
    })
    onSave,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProfileCustomizationSheet(profile: profile, onSave: onSave),
    );
  }

  @override
  State<ProfileCustomizationSheet> createState() =>
      _ProfileCustomizationSheetState();
}

class _ProfileCustomizationSheetState extends State<ProfileCustomizationSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late String _selectedTitleId;
  String? _selectedFrameId;
  late List<String> _pinnedIds;
  late bool _isPrivate;
  int _frameFilterIndex = 0; // 0 = All, 1 = Level, 2 = Achievements
  bool _isSaving = false;
  String? _nameErrorText;
  String? _feedbackMessage;
  bool _feedbackIsError = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.displayName);
    _bioController = TextEditingController(text: widget.profile.bio ?? '');
    _selectedTitleId = widget.profile.equippedTitleId ?? 'rookie';
    final rawFrameId = widget.profile.equippedFrameId;
    _selectedFrameId =
        (rawFrameId != null &&
            ProfileCustomization.isFrameUnlockedForProfile(
              rawFrameId,
              widget.profile,
            ))
        ? rawFrameId
        : null;
    _pinnedIds = List<String>.from(widget.profile.pinnedBadgeIds);
    _isPrivate = widget.profile.isPrivate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _togglePinnedBadge(String badgeId) {
    setState(() {
      if (_pinnedIds.contains(badgeId)) {
        _pinnedIds.remove(badgeId);
      } else if (_pinnedIds.length < ProfileCustomization.maxPinnedBadges) {
        _pinnedIds.add(badgeId);
      } else {
        _pinnedIds.removeAt(0);
        _pinnedIds.add(badgeId);
      }
    });
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    final l10n = S.of(context);
    final trimmedName = _nameController.text.trim();
    if (trimmedName.isEmpty) {
      setState(() {
        _nameErrorText = l10n.nameRequired;
        _feedbackMessage = l10n.nameRequired;
        _feedbackIsError = true;
      });
      return;
    }
    if (trimmedName.length > 80) {
      setState(() {
        _nameErrorText = l10n.profileNameTooLong;
        _feedbackMessage = l10n.profileNameTooLong;
        _feedbackIsError = true;
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _nameErrorText = null;
      _feedbackMessage = null;
    });
    final ok = await widget.onSave(
      displayName: trimmedName != widget.profile.displayName
          ? trimmedName
          : null,
      bio: _bioController.text.trim(),
      equippedTitleId: _selectedTitleId,
      equippedFrameId: _selectedFrameId,
      resetFrameToAuto: _selectedFrameId == null,
      pinnedBadgeIds: _pinnedIds,
      isPrivate: widget.profile.isGuest ? false : _isPrivate,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _isSaving = false;
        _feedbackMessage = l10n.somethingWentWrong;
        _feedbackIsError = true;
      });
    }
  }

  void _showLockedHint(String requirement) {
    setState(() {
      _feedbackMessage = S.of(context).profileLockedItemHint(requirement);
      _feedbackIsError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final unlockedBadges = widget.profile.allUnlockedBadges;

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.55,
      maxChildSize: 0.95,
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
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                child: Row(
                  children: [
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _nameController,
                      builder: (_, value, _) {
                        final previewName = value.text.trim().isEmpty
                            ? widget.profile.displayName
                            : value.text.trim();
                        return FramedProfileAvatar(
                          displayName: previewName,
                          photoUrl: widget.profile.photoUrl,
                          level: widget.profile.level,
                          equippedFrameId: _selectedFrameId,
                          profile: widget.profile,
                          league: widget.profile.league,
                          size: 52,
                        );
                      },
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.profileCustomizeTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(false),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: [
                    // ── Display Name / Nickname ──
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            l10n.profileEditNameTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _nameController,
                          builder: (_, value, _) => Text(
                            '${value.text.length}/80',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    NeumorphicInput(
                      controller: _nameController,
                      hintText: l10n.profileEditNameHint,
                      prefixIcon: Icons.person_outline_rounded,
                      inputFormatters: [LengthLimitingTextInputFormatter(80)],
                      onChanged: (_) {
                        if (_nameErrorText != null) {
                          setState(() => _nameErrorText = null);
                        }
                      },
                    ),
                    if (_nameErrorText != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _nameErrorText!,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),

                    // ── Account Privacy ──
                    if (widget.profile.isGuest)
                      NeuSurface(
                        depth: NeuDepth.inset,
                        borderRadius: AppRadius.cardRadius,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colorScheme.primary.withValues(
                                  alpha: 0.14,
                                ),
                              ),
                              child: Icon(
                                Icons.public_rounded,
                                color: colorScheme.primary,
                                size: 18,
                              ),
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
                      )
                    else
                      NeuSurface(
                        borderRadius: AppRadius.cardRadius,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: (_isPrivate
                                        ? const Color(0xFFF59E0B)
                                        : const Color(0xFF10B981))
                                    .withValues(alpha: 0.16),
                              ),
                              child: Icon(
                                _isPrivate
                                    ? Icons.lock_rounded
                                    : Icons.public_rounded,
                                color: _isPrivate
                                    ? const Color(0xFFF59E0B)
                                    : const Color(0xFF10B981),
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _isPrivate
                                        ? l10n.profilePrivateAccount
                                        : l10n.profilePublicAccount,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _isPrivate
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
                              value: _isPrivate,
                              activeColor: const Color(0xFFF59E0B),
                              onChanged: (val) =>
                                  setState(() => _isPrivate = val),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 18),

                    // ── Bio / Motto ──
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            l10n.profileBioLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _bioController,
                          builder: (_, value, _) => Text(
                            '${value.text.length}/${ProfileCustomization.maxBioLength}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    NeumorphicInput(
                      controller: _bioController,
                      hintText: l10n.profileBioHint,
                      prefixIcon: Icons.format_quote_rounded,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(
                          ProfileCustomization.maxBioLength,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Avatar Frames (Unlock by Level & Achievements) ──
                    Text(
                      l10n.profileFramesSection,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    NeumorphicPillToggle(
                      options: [
                        l10n.profileFramesFilterAll,
                        l10n.profileFramesFilterLevel,
                        l10n.profileFramesFilterAchievements,
                      ],
                      selectedIndex: _frameFilterIndex,
                      onSelect: (index) =>
                          setState(() => _frameFilterIndex = index),
                      isExpanded: true,
                      height: 34,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        if (_frameFilterIndex == 0)
                          GestureDetector(
                            onTap: () =>
                                setState(() => _selectedFrameId = null),
                            child: NeuSurface(
                              depth: _selectedFrameId == null
                                  ? NeuDepth.raised
                                  : NeuDepth.inset,
                              highlighted: _selectedFrameId == null,
                              accentColor: colorScheme.primary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              borderRadius: AppRadius.wellRadius,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _FramePreviewThumb(
                                    svgPath: ProfileCustomization
                                        .highestUnlockedFrameForProfile(
                                          widget.profile,
                                        )
                                        .svgPath,
                                    glowColor: colorScheme.primary,
                                    isUnlocked: true,
                                    showAutoBadge: true,
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        l10n.profileFrameAutoLabel,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      Text(
                                        ProfileUiHelpers.frameLabel(
                                          context,
                                          ProfileCustomization
                                              .highestUnlockedFrameForProfile(
                                                widget.profile,
                                              )
                                              .id,
                                        ),
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              fontSize: 10,
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ...ProfileCustomization.avatarFrames
                            .where((frame) {
                              if (_frameFilterIndex == 1) {
                                return !frame.isAchievementFrame;
                              }
                              if (_frameFilterIndex == 2) {
                                return frame.isAchievementFrame;
                              }
                              return true;
                            })
                            .map((frame) {
                              final unlocked =
                                  ProfileCustomization.isFrameUnlockedForProfile(
                                    frame.id,
                                    widget.profile,
                                  );
                              final selected = _selectedFrameId == frame.id;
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
                              final rarityColor =
                                  ProfileUiHelpers.rarityColor(frame.rarity);
                              return GestureDetector(
                                onTap: unlocked
                                    ? () => setState(() {
                                          _selectedFrameId = frame.id;
                                          _feedbackMessage = null;
                                        })
                                    : () => _showLockedHint(reqLabel),
                                child: NeuSurface(
                                  depth: selected
                                      ? NeuDepth.raised
                                      : NeuDepth.inset,
                                  highlighted: selected,
                                  accentColor: frame.glowColor,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  borderRadius: AppRadius.wellRadius,
                                  child: Opacity(
                                    opacity: unlocked ? 1.0 : 0.62,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _FramePreviewThumb(
                                          svgPath: frame.svgPath,
                                          glowColor: frame.glowColor,
                                          isUnlocked: unlocked,
                                        ),
                                        const SizedBox(width: 8),
                                        ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            maxWidth: 165,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      ProfileUiHelpers
                                                          .frameLabel(
                                                            context,
                                                            frame.id,
                                                          ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: theme
                                                          .textTheme
                                                          .labelMedium
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.bold,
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
                                                reqLabel,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: theme
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      fontSize: 10,
                                                      color: colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                              ),
                                              if (!unlocked &&
                                                  progressData.target > 1) ...[
                                                const SizedBox(height: 4),
                                                SizedBox(
                                                  width: 110,
                                                  child: NeumorphicProgressBar(
                                                    value:
                                                        progressData.progress,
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
                                ),
                              );
                            }),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // ── Competitive Titles ──
                    Text(
                      l10n.profileTitlesSection,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Column(
                      children: ProfileCustomization.titles.map((titleSpec) {
                        final unlocked = ProfileCustomization.isTitleUnlocked(
                          titleSpec.id,
                          widget.profile,
                        );
                        final selected = _selectedTitleId == titleSpec.id;
                        final meta = ProfileUiHelpers.titleMeta(
                          context,
                          titleSpec.id,
                        );
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: NeuSurface(
                            depth: selected ? NeuDepth.raised : NeuDepth.inset,
                            highlighted: selected,
                            accentColor: meta.color,
                            onTap: unlocked
                                ? () => setState(() {
                                    _selectedTitleId = titleSpec.id;
                                    _feedbackMessage = null;
                                  })
                                : () => _showLockedHint(meta.requirement),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            borderRadius: AppRadius.wellRadius,
                            child: Opacity(
                              opacity: unlocked ? 1.0 : 0.50,
                              child: Row(
                                children: [
                                  SvgPicture.asset(
                                    meta.svgPath,
                                    width: 24,
                                    height: 24,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          meta.title,
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: unlocked
                                                    ? meta.color
                                                    : colorScheme
                                                          .onSurfaceVariant,
                                              ),
                                        ),
                                        Text(
                                          meta.requirement,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: colorScheme
                                                    .onSurfaceVariant,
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
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // ── Pinned Showcase Badges (up to 3) ──
                    Text(
                      l10n.profilePinnedBadgesTitle(_pinnedIds.length),
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.profilePinBadgeHint,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (unlockedBadges.isEmpty)
                      Text(
                        l10n.badgeLockedStatus,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: unlockedBadges.map((badge) {
                          final isPinned = _pinnedIds.contains(badge.id);
                          final meta = ProfileUiHelpers.badgeMeta(
                            context,
                            badge.id,
                          );
                          final rarityColor = ProfileUiHelpers.rarityColor(
                            badge.rarity,
                          );
                          return GestureDetector(
                            onTap: () => _togglePinnedBadge(badge.id),
                            child: NeuSurface(
                              depth: isPinned
                                  ? NeuDepth.raised
                                  : NeuDepth.inset,
                              highlighted: isPinned,
                              accentColor: rarityColor,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              borderRadius: AppRadius.pillRadius,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SvgPicture.asset(
                                    meta.svgPath,
                                    width: 18,
                                    height: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    meta.title,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: isPinned
                                          ? rarityColor
                                          : colorScheme.onSurface,
                                    ),
                                  ),
                                  if (isPinned) ...[
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.push_pin_rounded,
                                      size: 13,
                                      color: rarityColor,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            
            
              if (_feedbackMessage != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.wellRadius,
                      color: (_feedbackIsError
                              ? colorScheme.error
                              : colorScheme.primary)
                          .withValues(alpha: 0.12),
                    ),
                    child: Text(
                      _feedbackMessage!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _feedbackIsError
                            ? colorScheme.error
                            : colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: NeumorphicButton(
                        text: l10n.cancel,
                        isPrimary: false,
                        height: 46,
                        onPressed: _isSaving
                            ? null
                            : () => Navigator.of(context).pop(false),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: NeumorphicButton(
                        text: l10n.save,
                        height: 46,
                        isLoading: _isSaving,
                        onPressed: _isSaving ? null : _submit,
                      ),
                    ),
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
      width: 34,
      height: 34,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 23,
            height: 23,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark
                  ? const Color(0xFF1F242D)
                  : ThemeUtils.debossedSurfaceColor(theme.cardColor, isDark),
            ),
          ),
          SvgPicture.asset(
            svgPath,
            width: 34,
            height: 34,
          ),
          if (!isUnlocked)
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.55),
              ),
              child: const Icon(
                Icons.lock_rounded,
                size: 11,
                color: Colors.white,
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
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
