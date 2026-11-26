import 'dart:math' as math;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/components/animated_setting_tile.dart';
import 'package:habit_tracker/core/providers/core_providers.dart';
import 'package:habit_tracker/core/routes/app_router.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/features/auth/presentation/providers/auth_providers.dart';
import 'package:habit_tracker/features/profile/domain/entities/league_tier.dart';
import 'package:habit_tracker/features/profile/domain/entities/profile_customization.dart';
import 'package:habit_tracker/features/profile/presentation/providers/profile_providers.dart';
import 'package:habit_tracker/features/profile/presentation/widgets/profile_ui_helpers.dart';
import 'package:habit_tracker/generated/l10n.dart';

class AccountSection extends ConsumerWidget {
  final AnimationController animationController;

  const AccountSection({super.key, required this.animationController});

  Future<void> _navigateToLogin(WidgetRef ref) async {
    final settingsStorage = ref.read(settingsStorageServiceProvider);
    await settingsStorage.setSkippedLogin(false);
    AppRouter.router.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(
      authNotifierProvider.select((state) => state.user),
    );
    final profile = ref.watch(
      profileNotifierProvider.select((state) => state.value?.bundle?.profile),
    );

    if (user != null) {
      return Column(
        children: [
          buildAnimatedUserCard(
            animationController,
            profile?.displayName ?? user.displayName ?? S.current.user,
            user.email ?? '',
            profile?.photoUrl ?? user.photoUrl,
            1,
            level: profile?.level ?? 1,
            equippedFrameId: profile != null
                ? ProfileCustomization.resolveFrameForProfile(profile).id
                : null,
            league: profile?.league ?? LeagueTier.bronze,
          ),
        ],
      );
    } else {
      return Column(
        children: [
          AnimatedSettingTile(
            animationController: animationController,
            index: 1,
            svgPath: 'assets/svg/setting/setting_login.svg',
            title: S.current.loginToAccount,
            subtitle: S.current.loginToEnableSync,
            onTap: () => _navigateToLogin(ref),
          ),
        ],
      );
    }
  }
}

Widget buildAccountSection(AnimationController animationController) {
  return AccountSection(animationController: animationController);
}

Widget buildAnimatedUserCard(
  AnimationController animationController,
  String name,
  String email,
  String? photoUrl,
  int index, {
  int level = 1,
  String? equippedFrameId,
  LeagueTier league = LeagueTier.bronze,
}) {
  final Animation<double> animation = CurvedAnimation(
    parent: animationController,
    curve: Interval(
      0.05 * (index % 10),
      math.min(0.05 * (index % 10) + 0.5, 1.0),
      curve: Curves.easeOutCubic,
    ),
  );

  return Builder(
    builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;

      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.08),
            end: Offset.zero,
          ).animate(animation),
          child: GestureDetector(
            onTap: () => context.push(AppRoutes.profile),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primaryContainer,
                    Theme.of(context).colorScheme.tertiaryContainer,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: AppRadius.cardRadius,
                boxShadow: AppShadows.softCard(isDark: isDark),
              ),
              child: Row(
                children: [
                  FramedProfileAvatar(
                    displayName: name,
                    photoUrl: photoUrl,
                    level: level,
                    equippedFrameId: equippedFrameId,
                    league: league,
                    size: 72,
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(
                              context,
                            ).colorScheme.onPrimaryContainer,
                            letterSpacing: 0.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color:
                                Theme.of(
                                  context,
                                ).colorScheme.onPrimaryContainer.withValues(
                                  alpha: 0.1,
                                ),
                            borderRadius: AppRadius.mdRadius,
                          ),
                          child: Text(
                            email,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.w500,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SvgPicture.asset(
                    'assets/svg/setting/setting_chevron_right.svg',
                    width: 24,
                    height: 24,
                    colorFilter: ColorFilter.mode(
                      Theme.of(context).colorScheme.onPrimaryContainer,
                      BlendMode.srcIn,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
