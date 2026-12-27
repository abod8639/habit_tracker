import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/core/utils/click_throttler.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/profile_customization.dart';
import '../helpers/profile_customization_visuals.dart';
import '../providers/profile_providers.dart';
import 'profile_ui_helpers.dart';

/// Attaches a reactive listener that surfaces a floating animated Neumorphic
/// XP gain / Level-Up / Badge-Unlock overlay toast whenever habits are completed.
abstract final class ProfileCelebrationHelper {
  static OverlayEntry? _activeOverlay;

  static void attach(WidgetRef ref, BuildContext context) {
    ref.listen<ProfileCelebrationEvent?>(
      profileNotifierProvider.select((s) => s.value?.pendingCelebration),
      (previous, next) {
        if (next == null || !context.mounted) return;

        final l10n = S.of(context);
        final appColors = context.appColors;
        final String title;
        final String subtitle;
        final String svgPath;
        final Color accentColor;

        if (next.unlockedFrameId != null) {
          final frameSpec = ProfileCustomization.frameById(
            next.unlockedFrameId!,
          );
          final frameName = ProfileUiHelpers.frameLabel(
            context,
            next.unlockedFrameId!,
          );
          title = next.xpGained > 0
              ? '${l10n.profileXpGainedTitle(next.xpGained)}  •  ${l10n.profileFrameUnlockedTitle}'
              : l10n.profileFrameUnlockedTitle;
          subtitle = l10n.profileFrameUnlockedBanner(frameName);
          svgPath =
              frameSpec?.svgPath ?? 'assets/svg/frames/frame_ignite_spark.svg';
          accentColor = ProfileCustomizationVisuals.frameGlowColor(
            next.unlockedFrameId!,
          );
        } else if (next.unlockedBadgeId != null) {
          final meta = ProfileUiHelpers.badgeMeta(
            context,
            next.unlockedBadgeId!,
          );
          title = next.xpGained > 0
              ? '${l10n.profileXpGainedTitle(next.xpGained)}  •  ${meta.title}'
              : meta.title;
          subtitle = l10n.profileBadgeUnlockedBanner(meta.title);
          svgPath = meta.svgPath;
          accentColor = AppColors.epicPurple;
        } else if (next.promotedLeague != null) {
          final leagueMeta = ProfileUiHelpers.leagueMeta(
            context,
            next.promotedLeague!,
          );
          title = l10n.profileLeaguePromotedTitle(leagueMeta.title);
          subtitle = l10n.profileLeaguePromotedBanner(leagueMeta.title);
          svgPath = leagueMeta.svgPath;
          accentColor = leagueMeta.color;
        } else if (next.newLevel != null) {
          title = next.xpGained > 0
              ? '${l10n.profileXpGainedTitle(next.xpGained)}  •  ${l10n.profileLevelLabel(next.newLevel!)}'
              : l10n.profileLevelLabel(next.newLevel!);
          subtitle = l10n.profileLevelUpBanner(next.newLevel!);
          svgPath = 'assets/svg/badges/badge_xp_master.svg';
          accentColor = appColors.warning;
        } else if (next.rankImprovedTo != null) {
          title = l10n.profileRankImprovedTitle(next.rankImprovedTo!);
          subtitle = l10n.profileRankImprovedBanner;
          svgPath = ProfileUiHelpers.trophySvg;
          accentColor = appColors.info;
        } else if (next.newBestStreak != null) {
          title = l10n.profileNewBestStreakTitle(next.newBestStreak!);
          subtitle = l10n.profileNewBestStreakBanner;
          svgPath = ProfileUiHelpers.flameSvg;
          accentColor = appColors.success;
        } else if (next.xpGained > 0) {
          title = l10n.profileXpGainedTitle(next.xpGained);
          subtitle = l10n.profileXpTotalHint(next.currentLevel, next.totalXp);
          svgPath = ProfileUiHelpers.flameSvg;
          accentColor = Theme.of(context).colorScheme.primary;
        } else {
          ref.read(profileNotifierProvider.notifier).clearPendingCelebration();
          return;
        }

        _showFloatingToast(
          context: context,
          title: title,
          subtitle: subtitle,
          svgPath: svgPath,
          accentColor: accentColor,
        );

        ref.read(profileNotifierProvider.notifier).clearPendingCelebration();
      },
    );
  }

  static void _showFloatingToast({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String svgPath,
    required Color accentColor,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    _dismissActive();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) => _FloatingXpToast(
        title: title,
        subtitle: subtitle,
        svgPath: svgPath,
        accentColor: accentColor,
        onTap: () {
          _dismissEntry(entry);
          if (context.mounted) {
            try {
              final currentLoc = GoRouterState.of(context).matchedLocation;
              if (currentLoc != AppRoutes.profile) {
                context.push(AppRoutes.profile);
              }
            } catch (e, stack) {
              AppLogger.warning(
                'Failed to navigate to profile from celebration banner',
                tag: 'ProfileCelebrationHelper',
                error: e,
                stackTrace: stack,
              );
            }
          }
        },
        onDismissed: () => _dismissEntry(entry),
      ),
    );

    _activeOverlay = entry;
    overlay.insert(entry);
  }

  static void _dismissEntry(OverlayEntry entry) {
    if (_activeOverlay == entry) {
      _activeOverlay = null;
    }
    if (entry.mounted) {
      entry.remove();
    }
  }

  static void _dismissActive() {
    final existing = _activeOverlay;
    _activeOverlay = null;
    if (existing != null && existing.mounted) {
      existing.remove();
    }
  }
}

class _FloatingXpToast extends StatefulWidget {
  final String title;
  final String subtitle;
  final String svgPath;
  final Color accentColor;
  final VoidCallback onTap;
  final VoidCallback onDismissed;

  const _FloatingXpToast({
    required this.title,
    required this.subtitle,
    required this.svgPath,
    required this.accentColor,
    required this.onTap,
    required this.onDismissed,
  });

  @override
  State<_FloatingXpToast> createState() => _FloatingXpToastState();
}

class _FloatingXpToastState extends State<_FloatingXpToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  late final Animation<double> _scale;
  final ClickThrottler _tapThrottler = ClickThrottler();
  Timer? _dismissTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      reverseDuration: const Duration(milliseconds: 240),
    );

    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInCubic,
    );

    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.35),
      end: Offset.zero,
    ).animate(curved);
    _scale = Tween<double>(begin: 0.92, end: 1.0).animate(curved);

    _controller.forward();
    _dismissTimer = Timer(const Duration(milliseconds: 2400), _dismiss);
  }

  Future<void> _dismiss() async {
    if (!mounted) return;
    await _controller.reverse();
    if (mounted) {
      widget.onDismissed();
    }
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _tapThrottler.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = context.isDark;
    final topPadding = MediaQuery.paddingOf(context).top;

    return Positioned(
      top: topPadding + 14,
      left: 20,
      right: 20,
      child: IgnorePointer(
        ignoring: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: FadeTransition(
              opacity: _opacity,
              child: SlideTransition(
                position: _slide,
                child: ScaleTransition(
                  scale: _scale,
                  child: Material(
                    color: AppColors.transparent,
                    child: GestureDetector(
                      onTap: () => _tapThrottler.run(widget.onTap),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: AppRadius.cardRadius,
                          gradient: ThemeUtils.softGradient(
                            baseColor: theme.cardColor,
                            isDark: isDark,
                          ),
                          border: Border.all(
                            color: widget.accentColor.withValues(
                              alpha: isDark ? 0.65 : 0.50,
                            ),
                            width: 1.4,
                          ),
                          boxShadow: [
                            ...AppShadows.softCard(isDark: isDark),
                            ...AppShadows.bloom(
                              color: widget.accentColor,
                              isDark: isDark,
                              blur: 14,
                              spread: 0.4,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: widget.accentColor.withValues(
                                  alpha: isDark ? 0.22 : 0.14,
                                ),
                                border: Border.all(
                                  color: widget.accentColor.withValues(
                                    alpha: 0.45,
                                  ),
                                ),
                              ),
                              child: SvgPicture.asset(widget.svgPath),
                            ),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: widget.accentColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    widget.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
