import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/components/my_app_bar.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/neumorphic_input.dart';
import 'package:habit_tracker/core/components/neumorphic_pill_toggle.dart';
import 'package:habit_tracker/core/components/page_entrance_transition.dart';
import 'package:habit_tracker/core/components/shimmer_effect.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/providers/core_providers.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/core/utils/keyboard_shortcuts.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/profile_bundle_entity.dart';
import '../../domain/entities/rival_duel_entity.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../providers/profile_providers.dart';
import '../widgets/badges_section_card.dart';
import '../widgets/duels_section_card.dart';
import '../widgets/leaderboard_section_card.dart';
import '../widgets/league_progress_card.dart';
import '../widgets/profile_celebration_helper.dart';
import '../widgets/profile_customization_sheet.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/share_profile_card_dialog.dart';
import '../widgets/streak_section_card.dart';
import '../widgets/weekly_quests_card.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  final FocusNode _focusNode = FocusNode();
  bool _hasPlayedEntrance = false;
  int _selectedSectionTab = 0; // 0 = Overview, 1 = Competition

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 650),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _triggerEntranceOnce() {
    if (_hasPlayedEntrance) return;
    _hasPlayedEntrance = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          _animationController.status == AnimationStatus.dismissed) {
        _animationController.forward();
      }
    });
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

  Future<void> _showCustomizeSheet(UserProfileEntity profile) async {
    final messenger = ScaffoldMessenger.of(context);
    final savedMsg = S.of(context).profileCustomizationSaved;

    final saved = await ProfileCustomizationSheet.show(
      context,
      profile: profile,
      onSave: ({
        String? bio,
        String? equippedTitleId,
        String? equippedFrameId,
        bool resetFrameToAuto = false,
        List<String>? pinnedBadgeIds,
        bool? isPrivate,
      }) => ref.read(profileNotifierProvider.notifier).updateCustomization(
        bio: bio,
        equippedTitleId: equippedTitleId,
        equippedFrameId: equippedFrameId,
        resetFrameToAuto: resetFrameToAuto,
        pinnedBadgeIds: pinnedBadgeIds,
        isPrivate: isPrivate,
      ),
    );

    if (saved == true && mounted) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(savedMsg),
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

    ProfileCelebrationHelper.attach(ref, context);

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

    final bool isInitialLoading = ref.watch(
      profileNotifierProvider.select((asyncVal) {
        final state = asyncVal.value;
        return state?.bundle == null &&
            (asyncVal.isLoading || (state?.isLoading ?? false));
      }),
    );
    final bool isFatalError = ref.watch(
      profileNotifierProvider.select((asyncVal) {
        final state = asyncVal.value;
        return state?.bundle == null &&
            (asyncVal.hasError || (state?.hasError ?? false));
      }),
    );
    final bool hasBundle = ref.watch(
      profileNotifierProvider.select((asyncVal) => asyncVal.value?.bundle != null),
    );

    if (hasBundle) {
      _triggerEntranceOnce();
    }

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
                const SliverPadding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  sliver: SliverToBoxAdapter(child: _ProfileSkeletonLoader()),
                )
              else if (isFatalError)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Consumer(
                    builder: (context, ref, _) {
                      final activeFailure = ref.watch(
                        profileNotifierProvider.select(
                          (s) => s.value?.activeFailure,
                        ),
                      );
                      final errorText = kReleaseMode
                          ? l10n.somethingWentWrong
                          : (activeFailure?.toMessage() ??
                                l10n.unexpectedError);
                      return Center(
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
                                errorText,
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
                      );
                    },
                  ),
                )
              else if (hasBundle)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _ProfileHeaderSlot(
                        animationController: _animationController,
                        onEditNameTap: _showEditNameDialog,
                        onCustomizeTap: _showCustomizeSheet,
                      ),
                      const SizedBox(height: 14),
                      PageEntranceTransition(
                        animationController: _animationController,
                        index: 1,
                        child: NeumorphicPillToggle(
                          options: [
                            l10n.profileOverviewTab,
                            l10n.profileCompetitionTab,
                          ],
                          icons: const [
                            Icons.dashboard_rounded,
                            Icons.emoji_events_rounded,
                          ],
                          selectedIndex: _selectedSectionTab,
                          onSelect: (index) {
                            if (_selectedSectionTab != index) {
                              setState(() => _selectedSectionTab = index);
                            }
                          },
                          isExpanded: true,
                          height: 42,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (_selectedSectionTab == 0)
                        _ProfileOverviewSection(
                          animationController: _animationController,
                        )
                      else
                        _ProfileCompetitionSection(
                          animationController: _animationController,
                          onSignInTap: _navigateToLogin,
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

class _ProfileHeaderSlot extends ConsumerWidget {
  final AnimationController animationController;
  final Future<void> Function(String currentName) onEditNameTap;
  final Future<void> Function(UserProfileEntity profile) onCustomizeTap;

  const _ProfileHeaderSlot({
    required this.animationController,
    required this.onEditNameTap,
    required this.onCustomizeTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(
      profileNotifierProvider.select((s) => s.value?.bundle?.profile),
    );
    if (profile == null) return const SizedBox.shrink();

    return PageEntranceTransition(
      animationController: animationController,
      index: 0,
      child: ProfileHeaderCard(
        profile: profile,
        onEditNameTap: () => onEditNameTap(profile.displayName),
        onCustomizeTap: () => onCustomizeTap(profile),
        onShareTap: () => ShareProfileCardDialog.show(context, profile),
      ),
    );
  }
}

class _ProfileOverviewSection extends ConsumerWidget {
  final AnimationController animationController;

  const _ProfileOverviewSection({required this.animationController});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(
      profileNotifierProvider.select((s) => s.value?.bundle?.profile),
    );
    final nextRival = ref.watch(
      profileNotifierProvider.select((s) => s.value?.nextWeeklyRival),
    );
    if (profile == null) return const SizedBox.shrink();

    return Column(
      children: [
        PageEntranceTransition(
          animationController: animationController,
          index: 2,
          child: LeagueProgressCard(
            profile: profile,
            nextRival: nextRival,
            onTapLeague: () => context.push(AppRoutes.leaderboard),
          ),
        ),
        const SizedBox(height: 16),
        PageEntranceTransition(
          animationController: animationController,
          index: 3,
          child: WeeklyQuestsCard(quests: profile.weeklyQuests),
        ),
        const SizedBox(height: 16),
        PageEntranceTransition(
          animationController: animationController,
          index: 4,
          child: StreakSectionCard(
            currentStreak: profile.currentStreak,
            bestStreak: profile.bestStreak,
            milestones: profile.streakMilestones,
          ),
        ),
        const SizedBox(height: 16),
        PageEntranceTransition(
          animationController: animationController,
          index: 5,
          child: BadgesSectionCard(badges: profile.badges),
        ),
      ],
    );
  }
}

class _ProfileCompetitionSection extends ConsumerWidget {
  final AnimationController animationController;
  final VoidCallback onSignInTap;

  const _ProfileCompetitionSection({
    required this.animationController,
    required this.onSignInTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ProfileBundleEntity? bundle = ref.watch(
      profileNotifierProvider.select((s) => s.value?.bundle),
    );
    final int selectedTab = ref.watch(
      profileNotifierProvider.select(
        (s) => s.value?.selectedLeaderboardTab ?? 0,
      ),
    );
    final topTen = ref.watch(
      profileNotifierProvider.select(
        (s) => s.value?.topTenLeaderboard ?? const [],
      ),
    );
    final outsideTopTen = ref.watch(
      profileNotifierProvider.select(
        (s) => s.value?.currentUserOutsideTopTen,
      ),
    );
    if (bundle == null) return const SizedBox.shrink();

    final hasVisibleDuels = bundle.duels.any(
      (d) => d.duel.status != DuelStatus.declined,
    );

    return Column(
      children: [
        if (hasVisibleDuels) ...[
          PageEntranceTransition(
            animationController: animationController,
            index: 2,
            child: DuelsSectionCard(
              duels: bundle.duels,
              currentUid: bundle.profile.uid,
              onRespondDuel: (duelId, accept) => ref
                  .read(profileNotifierProvider.notifier)
                  .respondToDuel(duelId: duelId, accept: accept),
            ),
          ),
          const SizedBox(height: 16),
        ],
        PageEntranceTransition(
          animationController: animationController,
          index: hasVisibleDuels ? 3 : 2,
          child: LeaderboardSectionCard(
            entries: topTen,
            friends: bundle.rivalsLeaderboard
                .where((e) => !e.isCurrentUser)
                .toList(),
            currentUserOutsideTopTen: outsideTopTen,
            selectedTab: selectedTab,
            onTabChanged: (index) => ref
                .read(profileNotifierProvider.notifier)
                .selectLeaderboardTab(index),
            isGuest: bundle.profile.isGuest,
            isCloudSynced: bundle.isCloudSynced,
            onSignInTap: onSignInTap,
            currentUserProfile: bundle.profile,
            cheeredTodayUids: bundle.cheeredTodayUids,
            rivalUids: bundle.rivalsLeaderboard.map((e) => e.uid).toSet(),
            duels: bundle.duels,
            friendRequests: bundle.friendRequests,
            onAddRivalByCode: (code) => ref
                .read(profileNotifierProvider.notifier)
                .addRivalByCodeWithError(code),
            onAddRivalByUid: (uid) =>
                ref.read(profileNotifierProvider.notifier).addRivalByUid(uid),
            onRemoveRival: (uid) =>
                ref.read(profileNotifierProvider.notifier).removeRival(uid),
            onSendCheer: (uid) =>
                ref.read(profileNotifierProvider.notifier).sendCheer(uid),
            onChallengeDuel: (uid, name) => ref
                .read(profileNotifierProvider.notifier)
                .createDuel(opponentUid: uid, opponentName: name),
            onSendFriendRequest: (code) => ref
                .read(profileNotifierProvider.notifier)
                .sendFriendRequestWithError(code),
            onRespondToFriendRequest: (reqId, accept) => ref
                .read(profileNotifierProvider.notifier)
                .respondToFriendRequest(requestId: reqId, accept: accept),
            onCancelFriendRequest: (reqId) => ref
                .read(profileNotifierProvider.notifier)
                .cancelFriendRequest(reqId),
          ),
        ),
      ],
    );
  }
}

class _ProfileSkeletonLoader extends StatelessWidget {
  const _ProfileSkeletonLoader();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final placeholderColor = ThemeUtils.debossedSurfaceColor(
      Theme.of(context).cardColor,
      isDark,
    );

    Widget bar({double? width, double height = 14}) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: placeholderColor,
          borderRadius: AppRadius.pillRadius,
        ),
      );
    }

    return ShimmerEffect(
      child: Column(
        children: [
          SoftCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: placeholderColor,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          bar(width: 140, height: 18),
                          const SizedBox(height: 10),
                          bar(width: 190, height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                bar(height: 10),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: NeuSurface(
                        depth: NeuDepth.inset,
                        height: 56,
                        borderRadius: AppRadius.wellRadius,
                        child: const SizedBox.shrink(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: NeuSurface(
                        depth: NeuDepth.inset,
                        height: 56,
                        borderRadius: AppRadius.wellRadius,
                        child: const SizedBox.shrink(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bar(width: 160, height: 16),
                const SizedBox(height: 16),
                bar(height: 44),
                const SizedBox(height: 12),
                bar(height: 10),
              ],
            ),
          ),
        ],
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
      setState(() {
        _isSaving = false;
        _errorText = l10n.somethingWentWrong;
      });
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
