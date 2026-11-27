import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/core/utils/click_throttler.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/profile_customization.dart';
import '../../domain/entities/user_profile_entity.dart';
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

/// Bottom sheet allowing the user to edit their nickname, bio, privacy,
/// avatar frame, competitive title, and pinned showcase badges.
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
              _SheetHeader(
                profile: widget.profile,
                nameController: _nameController,
                selectedFrameId: _selectedFrameId,
                isSaving: _isSaving,
                onClose: () {
                  if (!_isSaving && Navigator.of(context).canPop()) {
                    Navigator.of(context).pop(false);
                  }
                }.throttle(),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: [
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
                    const SizedBox(height: 18),
                    CustomizationPrivacyCard(
                      isGuest: widget.profile.isGuest,
                      isPrivate: _isPrivate,
                      onChanged: (val) => setState(() => _isPrivate = val),
                    ),
                    const SizedBox(height: 20),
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
                    const SizedBox(height: 20),
                    CustomizationTitlesSection(
                      profile: widget.profile,
                      selectedTitleId: _selectedTitleId,
                      onSelectTitle: (titleId) => setState(() {
                        _selectedTitleId = titleId;
                        _feedbackMessage = null;
                      }),
                      onLockedTap: _showLockedHint,
                    ),
                    const SizedBox(height: 16),
                    CustomizationPinnedBadgesSection(
                      unlockedBadges: widget.profile.allUnlockedBadges,
                      pinnedIds: _pinnedIds,
                      onToggleBadge: _togglePinnedBadge,
                    ),
                  ],
                ),
              ),
              if (_feedbackMessage != null)
                _InlineFeedbackBanner(
                  message: _feedbackMessage!,
                  isError: _feedbackIsError,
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

class _SheetHeader extends StatelessWidget {
  final UserProfileEntity profile;
  final TextEditingController nameController;
  final String? selectedFrameId;
  final bool isSaving;
  final VoidCallback onClose;

  const _SheetHeader({
    required this.profile,
    required this.nameController,
    required this.selectedFrameId,
    required this.isSaving,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = S.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Row(
        children: [
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: nameController,
            builder: (_, value, _) {
              final previewName = value.text.trim().isEmpty
                  ? profile.displayName
                  : value.text.trim();
              return FramedProfileAvatar(
                displayName: previewName,
                photoUrl: profile.photoUrl,
                level: profile.level,
                equippedFrameId: selectedFrameId,
                league: profile.league,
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
            onPressed: isSaving ? null : onClose,
            icon: const Icon(Icons.close_rounded, size: 20),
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
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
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
