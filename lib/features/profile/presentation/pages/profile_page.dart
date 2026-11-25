import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/components/my_app_bar.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/neumorphic_input.dart';
import 'package:habit_tracker/core/components/page_entrance_transition.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/providers/core_providers.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/core/utils/keyboard_shortcuts.dart';
import 'package:habit_tracker/features/habitstats/presentation/widget/stats_neumorphic_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../providers/profile_providers.dart';
import '../widgets/badges_section_card.dart';
import '../widgets/leaderboard_section_card.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/streak_section_card.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 650),
      vsync: this,
    );
    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(profileNotifierProvider.notifier).refreshProfile();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _navigateToLogin() async {
    final settingsStorage = ref.read(settingsStorageServiceProvider);
    await settingsStorage.setSkippedLogin(false);
    if (mounted) {
      context.go(AppRoutes.login);
    }
  }

  Future<void> _showEditNameDialog(String currentName) async {
    final messenger = ScaffoldMessenger.of(context);
    final updatedMessage = S.of(context).profileNameUpdated;

    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _EditDisplayNameDialog(
        initialName: currentName,
        onSave: (trimmed) => ref
            .read(profileNotifierProvider.notifier)
            .updateDisplayName(trimmed),
      ),
    );

    if (saved == true && mounted) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(updatedMessage),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = S.of(context);
    final asyncVal = ref.watch(profileNotifierProvider);
    final state = asyncVal.value ?? const ProfileState();

    ref.listen<Failure?>(
      profileNotifierProvider.select((s) => s.value?.activeFailure),
      (prev, nextFailure) {
        if (nextFailure != null && mounted) {
          final message = kReleaseMode
              ? l10n.somethingWentWrong
              : nextFailure.toMessage();
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: colorScheme.error,
              behavior: SnackBarBehavior.floating,
              action: SnackBarAction(
                label: l10n.retry,
                textColor: Colors.white,
                onPressed: () =>
                    ref.read(profileNotifierProvider.notifier).refreshProfile(),
              ),
            ),
          );
          ref.read(profileNotifierProvider.notifier).clearActiveFailure();
        }
      },
    );

    final bool isInitialLoading =
        state.bundle == null && (asyncVal.isLoading || state.isLoading);
    final bool isFatalError =
        state.bundle == null && (asyncVal.hasError || state.hasError);

    return KeyboardListener(
      autofocus: true,
      focusNode: _focusNode,
      onKeyEvent: (KeyEvent event) => AppKeyboardShortcuts.handlePageKey(event),
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: RefreshIndicator(
          onRefresh: () =>
              ref.read(profileNotifierProvider.notifier).refreshProfile(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              MySliverAppBar(title: l10n.profilePageTitle),
              if (isInitialLoading)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: StatsNeumorphicTheme.wellDecoration(
                        context,
                        borderRadius: AppRadius.dialog,
                      ),
                      padding: const EdgeInsets.all(16),
                      child: CircularProgressIndicator(
                        strokeWidth: 2.8,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                )
              else if (isFatalError)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 56,
                            color: colorScheme.error,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            state.activeFailure?.toMessage() ??
                                l10n.unexpectedError,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 20),
                          NeumorphicButton(
                            text: l10n.retry,
                            width: 160,
                            height: 48,
                            onPressed: () => ref
                                .read(profileNotifierProvider.notifier)
                                .refreshProfile(),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (state.bundle != null)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      PageEntranceTransition(
                        animationController: _animationController,
                        index: 0,
                        child: ProfileHeaderCard(
                          profile: state.bundle!.profile,
                          onEditNameTap: () => _showEditNameDialog(
                            state.bundle!.profile.displayName,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      PageEntranceTransition(
                        animationController: _animationController,
                        index: 1,
                        child: StreakSectionCard(
                          currentStreak: state.bundle!.profile.currentStreak,
                          milestones: state.bundle!.profile.streakMilestones,
                        ),
                      ),
                      const SizedBox(height: 16),
                      PageEntranceTransition(
                        animationController: _animationController,
                        index: 2,
                        child: BadgesSectionCard(
                          badges: state.bundle!.profile.badges,
                        ),
                      ),
                      const SizedBox(height: 16),
                      PageEntranceTransition(
                        animationController: _animationController,
                        index: 3,
                        child: LeaderboardSectionCard(
                          entries: state.topTenLeaderboard,
                          currentUserOutsideTopTen:
                              state.currentUserOutsideTopTen,
                          selectedTab: state.selectedLeaderboardTab,
                          onTabChanged: (index) => ref
                              .read(profileNotifierProvider.notifier)
                              .selectLeaderboardTab(index),
                          isGuest: state.bundle!.profile.isGuest,
                          isCloudSynced: state.bundle!.isCloudSynced,
                          onSignInTap: _navigateToLogin,
                        ),
                      ),
                      const SizedBox(height: 32),
                    ]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditDisplayNameDialog extends StatefulWidget {
  final String initialName;
  final Future<bool> Function(String trimmedName) onSave;

  const _EditDisplayNameDialog({
    required this.initialName,
    required this.onSave,
  });

  @override
  State<_EditDisplayNameDialog> createState() => _EditDisplayNameDialogState();
}

class _EditDisplayNameDialogState extends State<_EditDisplayNameDialog> {
  late final TextEditingController _controller;
  String? _errorText;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    final l10n = S.of(context);
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      setState(() => _errorText = l10n.nameRequired);
      return;
    }
    if (trimmed.length > 80) {
      setState(() => _errorText = l10n.profileNameTooLong);
      return;
    }

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    final ok = await widget.onSave(trimmed);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 380),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: AppRadius.dialogRadius,
          gradient: ThemeUtils.softGradient(
            baseColor: theme.cardColor,
            isDark: isDark,
          ),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: isDark ? 0.40 : 0.25),
            width: 1.2,
          ),
          boxShadow: AppShadows.softCard(isDark: isDark),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.badge_outlined,
                    color: colorScheme.primary,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.profileEditNameTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              NeumorphicInput(
                controller: _controller,
                hintText: l10n.profileEditNameHint,
                autofocus: true,
                prefixIcon: Icons.person_outline_rounded,
                inputFormatters: [LengthLimitingTextInputFormatter(80)],
                onChanged: (_) {
                  if (_errorText != null) {
                    setState(() => _errorText = null);
                  }
                },
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorText!,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: NeumorphicButton(
                      text: l10n.cancel,
                      isPrimary: false,
                      height: 44,
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(false),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: NeumorphicButton(
                      text: l10n.save,
                      height: 44,
                      isLoading: _isSaving,
                      onPressed: _isSaving ? null : _submit,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
