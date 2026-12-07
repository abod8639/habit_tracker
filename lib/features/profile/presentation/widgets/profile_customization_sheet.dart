import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/core/utils/click_throttler.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/badge_entity.dart';
import '../../domain/entities/profile_customization.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../helpers/profile_customization_visuals.dart';
import 'customization/customization_frames_section.dart';
import 'customization/customization_identity_fields.dart';
import 'customization/customization_pinned_badges_section.dart';
import 'customization/customization_privacy_card.dart';
import 'customization/customization_titles_section.dart';
import 'profile_ui_helpers.dart';

typedef SaveProfileCustomizationCallback = Future<bool> Function({
  String? displayName,
  String? bio,
  String? equippedTitleId,
  String? equippedFrameId,
  bool resetFrameToAuto,
  List<String>? pinnedBadgeIds,
  bool? isPrivate,
});

/// Bottom sheet Identity Studio allowing the user to customize their nickname,
/// bio, privacy, avatar frame, competitive title, and pinned showcase badges
/// with a real-time live preview card.
class ProfileCustomizationSheet extends StatefulWidget {
  final UserProfileEntity profile;
  final SaveProfileCustomizationCallback onSave;

  const ProfileCustomizationSheet({
    super.key,
    required this.profile,
    required this.onSave,
  });

  static Future<bool?> show(
    BuildContext context, {
    required UserProfileEntity profile,
    required SaveProfileCustomizationCallback onSave,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) =>
          ProfileCustomizationSheet(profile: profile, onSave: onSave),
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
  int _frameFilterIndex = 0;
  late List<String> _pinnedIds;
  late bool _isPrivate;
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

  void _showLockedHint(String requirement) {
    setState(() {
      _feedbackMessage = S.of(context).profileLockedItemHint(requirement);
      _feedbackIsError = false;
    });
  }

  String? _validateName(String trimmedName, S l10n) {
    if (trimmedName.isEmpty) return l10n.nameRequired;
    if (trimmedName.length > 80) return l10n.profileNameTooLong;
    return null;
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    final l10n = S.of(context);
    final trimmedName = _nameController.text.trim();
    final nameError = _validateName(trimmedName, l10n);
    if (nameError != null) {
      setState(() {
        _nameErrorText = nameError;
        _feedbackMessage = nameError;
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.88,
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
              _SheetTopBar(
                title: l10n.profileCustomizeTitle,
                isSaving: _isSaving,
                onClose: () {
                  if (!_isSaving && Navigator.of(context).canPop()) {
                    Navigator.of(context).pop(false);
                  }
                }.throttle(),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _IdentityStudioPreviewCard(
                        profile: widget.profile,
                        nameController: _nameController,
                        bioController: _bioController,
                        selectedFrameId: _selectedFrameId,
                        selectedTitleId: _selectedTitleId,
                        pinnedBadgeIds: _pinnedIds,
                      ),
                      const SizedBox(height: 14),
                      CustomizationIdentityFields(
                        nameController: _nameController,
                        bioController: _bioController,
                        nameErrorText: _nameErrorText,
                        onNameChanged: () {
                          if (_nameErrorText != null) {
                            setState(() => _nameErrorText = null);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      CustomizationPrivacyCard(
                        isGuest: widget.profile.isGuest,
                        isPrivate: _isPrivate,
                        onChanged: (val) => setState(() => _isPrivate = val),
                      ),
                      const SizedBox(height: 14),
                      CustomizationFramesSection(
                        profile: widget.profile,
                        selectedFrameId: _selectedFrameId,
                        filterIndex: _frameFilterIndex,
                        onFilterChanged: (index) =>
                            setState(() => _frameFilterIndex = index),
                        onSelectFrame: (frameId) => setState(() {
                          _selectedFrameId = frameId;
                          _feedbackMessage = null;
                        }),
                        onLockedTap: _showLockedHint,
                      ),
                      const SizedBox(height: 14),
                      CustomizationTitlesSection(
                        profile: widget.profile,
                        selectedTitleId: _selectedTitleId,
                        onSelectTitle: (titleId) => setState(() {
                          _selectedTitleId = titleId;
                          _feedbackMessage = null;
                        }),
                        onLockedTap: _showLockedHint,
                      ),
                      const SizedBox(height: 14),
                      CustomizationPinnedBadgesSection(
                        unlockedBadges: widget.profile.allUnlockedBadges,
                        pinnedIds: _pinnedIds,
                        onToggleBadge: _togglePinnedBadge,
                      ),
                    ],
                  ),
                ),
              ),
              if (_feedbackMessage != null)
                _InlineFeedbackBanner(
                  message: _feedbackMessage!,
                  isError: _feedbackIsError,
                ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  border: Border(
                    top: BorderSide(
                      color: ThemeUtils.subtleBorderColor(isDark),
                      width: 0.8,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: NeumorphicButton(
                        text: l10n.cancel,
                        isPrimary: false,
                        height: 46,
                        onPressed: _isSaving
                            ? null
                            : () {
                                if (!_isSaving &&
                                    Navigator.of(context).canPop()) {
                                  Navigator.of(context).pop(false);
                                }
                              }.throttle(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: NeumorphicButton(
                        text: l10n.save,
                        height: 46,
                        isLoading: _isSaving,
                        onPressed: _isSaving ? null : _submit.throttleAsync(),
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

class _SheetTopBar extends StatelessWidget {
  final String title;
  final bool isSaving;
  final VoidCallback onClose;

  const _SheetTopBar({
    required this.title,
    required this.isSaving,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 8),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorScheme.primary.withValues(alpha: 0.14),
            ),
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 17,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            onPressed: isSaving ? null : onClose,
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}

class _IdentityStudioPreviewCard extends StatelessWidget {
  final UserProfileEntity profile;
  final TextEditingController nameController;
  final TextEditingController bioController;
  final String? selectedFrameId;
  final String selectedTitleId;
  final List<String> pinnedBadgeIds;

  const _IdentityStudioPreviewCard({
    required this.profile,
    required this.nameController,
    required this.bioController,
    required this.selectedFrameId,
    required this.selectedTitleId,
    required this.pinnedBadgeIds,
  });

  BadgeEntity? _findBadge(String id) {
    for (final badge in profile.allUnlockedBadges) {
      if (badge.id == id) return badge;
    }
    for (final badge in profile.badges) {
      if (badge.id == id) return badge;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);

    final resolvedFrame = ProfileCustomization.resolveFrameForProfile(
      profile,
      overrideFrameId: selectedFrameId,
    );
    final leagueMeta = ProfileUiHelpers.leagueMeta(context, profile.league);
    final titleMeta = ProfileUiHelpers.titleMeta(context, selectedTitleId);
    final frameGlow = resolvedFrame.id == 'classic'
        ? leagueMeta.color
        : ProfileCustomizationVisuals.frameGlowColor(resolvedFrame.id);

    final unlockedFrames = ProfileCustomization.avatarFrames
        .where((f) => ProfileCustomization.isFrameUnlockedForProfile(f.id, profile))
        .length;
    final unlockedTitles = ProfileCustomization.titles
        .where((t) => ProfileCustomization.isTitleUnlocked(t.id, profile))
        .length;
    final unlockedBadges = profile.allUnlockedBadges.length;

    return SoftCard(
      padding: const EdgeInsets.all(16),
      child: AnimatedBuilder(
        animation: Listenable.merge([nameController, bioController]),
        builder: (context, _) {
          final previewName = nameController.text.trim().isEmpty
              ? profile.displayName
              : nameController.text.trim();
          final previewBio = bioController.text.trim();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              frameGlow.withValues(alpha: isDark ? 0.34 : 0.22),
                              AppColors.transparent,
                            ],
                          ),
                        ),
                      ),
                      FramedProfileAvatar(
                        displayName: previewName,
                        photoUrl: profile.photoUrl,
                        level: profile.level,
                        equippedFrameId: selectedFrameId,
                        profile: profile,
                        league: profile.league,
                        size: 64,
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          previewName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        if (previewBio.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            previewBio,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            SvgNeuPill(
                              label: titleMeta.title,
                              svgPath: titleMeta.svgPath,
                              color: titleMeta.color,
                            ),
                            SvgNeuPill(
                              label: leagueMeta.title,
                              svgPath: leagueMeta.svgPath,
                              color: leagueMeta.color,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              NeuSurface(
                depth: NeuDepth.inset,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                borderRadius: AppRadius.wellRadius,
                child: Row(
                  children: [
                    // 3 Live Showcase Trophy Slots
                    for (int i = 0; i < ProfileCustomization.maxPinnedBadges; i++)
                      Padding(
                        padding: EdgeInsetsDirectional.only(end: i < 2 ? 6 : 0),
                        child: _PreviewTrophySlot(
                          badge: i < pinnedBadgeIds.length
                              ? _findBadge(pinnedBadgeIds[i])
                              : null,
                        ),
                      ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          _VaultCountBadge(
                            icon: Icons.auto_awesome_rounded,
                            label:
                                '$unlockedFrames/${ProfileCustomization.avatarFrames.length}',
                            color: frameGlow,
                          ),
                          _VaultCountBadge(
                            icon: Icons.military_tech_rounded,
                            label:
                                '$unlockedTitles/${ProfileCustomization.titles.length}',
                            color: titleMeta.color,
                          ),
                          _VaultCountBadge(
                            icon: Icons.workspace_premium_rounded,
                            label: '$unlockedBadges',
                            color: context.appColors.warning,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (selectedFrameId == null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 12,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        '${l10n.profileFrameAutoLabel}: ${ProfileUiHelpers.frameLabel(context, resolvedFrame.id)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _PreviewTrophySlot extends StatelessWidget {
  final BadgeEntity? badge;

  const _PreviewTrophySlot({required this.badge});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (badge == null) {
      return Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: theme.colorScheme.onSurface.withValues(
            alpha: isDark ? 0.06 : 0.04,
          ),
          border: Border.all(
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.22),
            width: 0.9,
          ),
        ),
        child: Icon(
          Icons.add_rounded,
          size: 13,
          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
        ),
      );
    }

    final meta = ProfileUiHelpers.badgeMeta(context, badge!.id);
    final rarityColor = ProfileUiHelpers.rarityColor(badge!.rarity);
    return SvgBadgeEmblem(
      svgPath: meta.svgPath,
      accentColor: rarityColor,
      size: 30,
      isUnlocked: true,
    );
  }
}

class _VaultCountBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _VaultCountBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: AppRadius.pillRadius,
        color: color.withValues(alpha: isDark ? 0.18 : 0.10),
        border: Border.all(
          color: color.withValues(alpha: 0.30),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineFeedbackBanner extends StatelessWidget {
  final String message;
  final bool isError;

  const _InlineFeedbackBanner({required this.message, required this.isError});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isError
        ? theme.colorScheme.error
        : theme.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: AppRadius.wellRadius,
          color: color.withValues(alpha: 0.12),
        ),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
