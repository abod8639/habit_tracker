import 'dart:math' as math;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/guards/ai_guard.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/theme/app_theme.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/ai_chat/presentation/pages/ai_chat_page.dart';
import 'package:habit_tracker/features/generate_plan/presentation/pages/category_selection_screen.dart';
import 'package:habit_tracker/features/habitstats/presentation/pages/habit_stats_page.dart';
import 'package:habit_tracker/features/home/presentation/utils/habit_image_scan_helper.dart';
import 'package:habit_tracker/features/home/presentation/widget/add_habit_fab_menu.dart';
import 'package:habit_tracker/features/profile/presentation/pages/leaderboard_page.dart';
import 'package:habit_tracker/features/setting/presentation/pages/settings_page.dart';
import 'package:habit_tracker/generated/l10n.dart';

/// A modern, curved floating Bottom Navigation Bar fully wired to the application's
/// design system and theme tokens in `/core/theme/`.
///
/// Features:
/// - Smooth organic curved scoop cutout for the central Floating Action Button.
/// - Left buttons: Navigate to [HabitStatsPage] and [LeaderboardPage].
/// - Center FloatingActionButton: Fans out 3 creation modes (Scan Image, Manual Add, Generate Plan).
/// - Right buttons: Navigate to [AiChatPage] (protected by [AiGuard]) and [SettingsPage].
/// - Dynamic Neumorphic surface, lighting, and shadows derived directly from [ThemeData], [ThemeUtils], and [AppShadows].
class CurvedBottomNavBar extends StatelessWidget {
  /// Callback when the manual habit creation option is chosen.
  final VoidCallback onAddHabit;

  /// Optional override for the image-scan habit extraction option.
  final VoidCallback? onScanImage;

  /// Optional override for navigating to the plan category selection screen.
  final VoidCallback? onGeneratePlan;

  /// Count of pending incoming friend requests shown as a danger badge on Leaderboard.
  final int pendingFriendRequestsCount;

  /// Count of pending incoming 1v1 duel invites shown as a separate duelPink badge on Leaderboard.
  final int pendingDuelsCount;

  const CurvedBottomNavBar({
    super.key,
    required this.onAddHabit,
    this.onScanImage,
    this.onGeneratePlan,
    this.pendingFriendRequestsCount = 0,
    this.pendingDuelsCount = 0,
  });

  static const double _barHeight = 66.0;
  static const double _fabOverflow = 24.0;
  static const double _totalHeight = _barHeight + _fabOverflow;
  static const double _fabSize = 54.0;

  void _pushRoute(BuildContext context, String route, Widget fallbackPage) {
    HapticFeedback.lightImpact();
    try {
      context.push(route);
    } catch (e) {
      AppLogger.warning(
        'GoRouter push $route failed, falling back to MaterialPageRoute: $e',
        tag: 'CurvedBottomNavBar',
      );
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => fallbackPage),
      );
    }
  }

  void _navigateToAiChat(BuildContext context) {
    HapticFeedback.lightImpact();
    AiGuard.protect(
      context,
      onValid: () => _pushRoute(
        context,
        AppRoutes.aiCoach,
        const AiChatPage(),
      ),
    );
  }

  void _navigateToPlanCategories(BuildContext context) {
    HapticFeedback.lightImpact();
    AiGuard.protect(
      context,
      onValid: () => _pushRoute(
        context,
        AppRoutes.categorySelection,
        const CategorySelectionScreen(),
      ),
    );
  }

  void _handleScanImage(BuildContext context) {
    HapticFeedback.lightImpact();
    HabitImageScanHelper.show(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final isDark = context.isDark;
    final appColors = context.appColors;
    final primaryColor = context.colorScheme.primary;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: math.max(bottomPadding, 14.0),
      ),
      child: SizedBox(
        height: _totalHeight,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            // ── Curved Bar Background Surface ──────────────────────────────
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              bottom: 0,
              child: CustomPaint(
                painter: _CurvedBarPainter(
                  isDark: isDark,
                  baseColor: theme.cardColor,
                  yTop: _fabOverflow,
                  barHeight: _barHeight,
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: _barHeight,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  children: [
                    // Left 1: Stats

                    Expanded(
                      child: Center(
                        child: _NavBarItem(
                          svgPath: 'assets/svg/home/nav_leaderboard_badge.svg',
                          activeSvgPath:
                              'assets/svg/home/nav_leaderboard_badge.svg',
                          tooltip: S.of(context).drawerTopTenRank,
                          isDark: isDark,
                          accentColor: const Color(0xFFF59E0B),
                          surfaceColor: theme.cardColor,
                          primaryBadgeCount: pendingFriendRequestsCount,
                          primaryBadgeColor: appColors.danger,
                          primaryBadgeKey: const ValueKey(
                            'nav_badge_friend_requests',
                          ),
                          secondaryBadgeCount: pendingDuelsCount,
                          secondaryBadgeColor: AppColors.duelPink,
                          secondaryBadgeKey: const ValueKey('nav_badge_duels'),
                          onTap: () => _pushRoute(
                            context,
                            AppRoutes.leaderboard,
                            const LeaderboardPage(),
                          ),
                        ),
                      ),
                    ),

                    // ── Navigation Buttons (Stats, Leaderboard | AI Coach, Settings) ──
                    const SizedBox(width: 10),

                    // Left 2: Leaderboard
                    Expanded(
                      child: Center(
                        child: _NavBarItem(
                          svgPath: 'assets/svg/home/nav_stats_badge.svg',
                          activeSvgPath: 'assets/svg/home/nav_stats_badge.svg',
                          tooltip: S.of(context).drawerReat,
                          isDark: isDark,
                          accentColor: appColors.drawerStatsIcon,
                          surfaceColor: theme.cardColor,
                          onTap: () => _pushRoute(
                            context,
                            AppRoutes.stats,
                            const HabitStatsPage(),
                          ),
                        ),
                      ),
                    ),

                    // Middle spacing reserved for the central scoop & FAB
                    const SizedBox(width: 86),

                    // Right 1: AI Coach
                    Expanded(
                      child: Center(
                        child: _NavBarItem(
                          svgPath: 'assets/svg/home/nav_ai_coach_badge.svg',
                          activeSvgPath:
                              'assets/svg/home/nav_ai_coach_badge.svg',
                          tooltip: S.of(context).aiCoach,
                          isDark: isDark,
                          accentColor: appColors.drawerAiIcon,
                          surfaceColor: theme.cardColor,
                          hasSparkleBadge: true,
                          onTap: () => _navigateToAiChat(context),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    // Right 2: Settings
                    Expanded(
                      child: Center(
                        child: _NavBarItem(
                          svgPath: 'assets/svg/home/nav_settings_badge.svg',
                          activeSvgPath:
                              'assets/svg/home/nav_settings_badge.svg',
                          tooltip: S.of(context).drawerSetting,
                          isDark: isDark,
                          accentColor: appColors.drawerSettingsIcon,
                          surfaceColor: theme.cardColor,
                          onTap: () => _pushRoute(
                            context,
                            AppRoutes.settings,
                            const SettingsPage(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Central Floating Action Button (3-Option Speed Dial) ────────
            Positioned(
              top: 3,
              child: AddHabitFabMenu(
                size: _fabSize,
                primaryColor: primaryColor,
                isDark: isDark,
                onManualAdd: onAddHabit,
                onScanImage: onScanImage ?? () => _handleScanImage(context),
                onGeneratePlan:
                    onGeneratePlan ?? () => _navigateToPlanCategories(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom painter that draws the smooth curved notch and rounded floating bar
/// driven dynamically by [AppRadius], [AppShadows], and [ThemeUtils].
class _CurvedBarPainter extends CustomPainter {
  final bool isDark;
  final Color baseColor;
  final double yTop;
  final double barHeight;

  const _CurvedBarPainter({
    required this.isDark,
    required this.baseColor,
    required this.yTop,
    required this.barHeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double yBot = yTop + barHeight;
    final double cx = w / 2;
    final double r = AppRadius.dialog; // 28.0 from AppRadius design tokens
    const double notchSpread = 48.0; // Half width of scoop
    const double notchDepth = 34.0; // Depth of notch scoop

    final path = Path()
      ..moveTo(r, yTop)
      // Left shoulder
      ..lineTo(cx - notchSpread, yTop)
      // Smooth cubic scoop down to center valley
      ..cubicTo(
        cx - notchSpread * 0.46,
        yTop,
        cx - notchSpread * 0.36,
        yTop + notchDepth,
        cx,
        yTop + notchDepth,
      )
      // Smooth cubic scoop back up to right shoulder
      ..cubicTo(
        cx + notchSpread * 0.36,
        yTop + notchDepth,
        cx + notchSpread * 0.46,
        yTop,
        cx + notchSpread,
        yTop,
      )
      // Top right straight line
      ..lineTo(w - r, yTop)
      // Top right corner
      ..arcToPoint(Offset(w, yTop + r), radius: Radius.circular(r))
      // Right vertical edge
      ..lineTo(w, yBot - r)
      // Bottom right corner
      ..arcToPoint(Offset(w - r, yBot), radius: Radius.circular(r))
      // Bottom horizontal line
      ..lineTo(r, yBot)
      // Bottom left corner
      ..arcToPoint(Offset(0, yBot - r), radius: Radius.circular(r))
      // Left vertical edge
      ..lineTo(0, yTop + r)
      // Top left corner
      ..arcToPoint(Offset(r, yTop), radius: Radius.circular(r))
      ..close();

    // ── Drop Shadows from AppShadows Engine ──────────────────────────────────
    final darkShadow = AppShadows.darkShadowColor(isDark);
    final lightShadow = AppShadows.lightShadowColor(isDark);

    // Primary ambient depth shadow
    final shadowPaint1 = Paint()
      ..color = darkShadow.withValues(alpha: isDark ? 0.65 : 0.20)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, isDark ? 16 : 18);
    canvas.drawPath(path.shift(const Offset(0, 6)), shadowPaint1);

    // Secondary contact/light shadow
    final shadowPaint2 = Paint()
      ..color = isDark
          ? darkShadow.withValues(alpha: 0.35)
          : lightShadow.withValues(alpha: 0.60)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawPath(path.shift(const Offset(0, 2)), shadowPaint2);

    // ── Surface Fill Gradient using ThemeUtils ──────────────────────────────
    final surfaceRect = Rect.fromLTWH(0, yTop, w, barHeight);
    final surfacePaint = Paint()
      ..shader = ThemeUtils.softGradient(
        baseColor: baseColor,
        isDark: isDark,
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(surfaceRect);
    canvas.drawPath(path, surfacePaint);

    // ── Subtle Glass/Neumorphic Outer Stroke using ThemeUtils ────────────────
    final borderStartColor = ThemeUtils.subtleBorderColor(isDark);
    final borderEndColor = borderStartColor.withValues(
      alpha: isDark ? 0.03 : 0.20,
    );

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [borderStartColor, borderEndColor],
      ).createShader(surfaceRect);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _CurvedBarPainter oldDelegate) {
    return oldDelegate.isDark != isDark ||
        oldDelegate.baseColor != baseColor ||
        oldDelegate.yTop != yTop ||
        oldDelegate.barHeight != barHeight;
  }
}

/// An interactive navigation item in the bottom bar with tactile feedback and active indicator,
/// styled with [ThemeUtils] and [AppRadius].
class _NavBarItem extends StatefulWidget {
  final String svgPath;
  final String activeSvgPath;
  final String tooltip;
  final bool isDark;
  final Color accentColor;
  final Color surfaceColor;
  final bool hasSparkleBadge;
  final int primaryBadgeCount;
  final Color? primaryBadgeColor;
  final Key? primaryBadgeKey;
  final int secondaryBadgeCount;
  final Color? secondaryBadgeColor;
  final Key? secondaryBadgeKey;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.svgPath,
    required this.activeSvgPath,
    required this.tooltip,
    required this.isDark,
    required this.accentColor,
    required this.surfaceColor,
    this.hasSparkleBadge = false,
    this.primaryBadgeCount = 0,
    this.primaryBadgeColor,
    this.primaryBadgeKey,
    this.secondaryBadgeCount = 0,
    this.secondaryBadgeColor,
    this.secondaryBadgeKey,
    required this.onTap,
  });

  @override
  State<_NavBarItem> createState() => _NavBarItemState();
}

class _NavBarItemState extends State<_NavBarItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _scaleAnimation;
  bool _isPressed = false;
  double size = 40;
  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.88).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    setState(() => _isPressed = true);
    _animController.forward();
  }

  void _onTapUp(TapUpDetails _) {
    setState(() => _isPressed = false);
    _animController.reverse();
    widget.onTap();
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
    _animController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final accentColor = widget.accentColor;

    return Tooltip(
      message: widget.tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            width: 60,
            height: 54,
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      curve: Curves.easeOutCubic,
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: _isPressed
                            ? AppShadows.bloom(
                                color: accentColor,
                                isDark: isDark,
                                blur: 10,
                                spread: 0.4,
                              )
                            : AppShadows.dotIndicator(isDark: isDark),
                      ),
                      child: Opacity(
                        opacity: _isPressed ? 1.0 : 0.94,
                        child: SvgPicture.asset(
                          _isPressed ? widget.activeSvgPath : widget.svgPath,
                          width: size,
                          height: size,
                        ),
                      ),
                    ),
                    if (widget.primaryBadgeCount > 0)
                      Positioned(
                        top: -4,
                        right: -5,
                        child: _NavCountBadge(
                          key: widget.primaryBadgeKey,
                          count: widget.primaryBadgeCount,
                          color:
                              widget.primaryBadgeColor ??
                              context.appColors.danger,
                        ),
                      ),
                    if (widget.secondaryBadgeCount > 0)
                      Positioned(
                        top: -4,
                        left: -5,
                        child: _NavCountBadge(
                          key: widget.secondaryBadgeKey,
                          count: widget.secondaryBadgeCount,
                          color:
                              widget.secondaryBadgeColor ?? AppColors.duelPink,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),

                // Subtle indicator line matching the active indicator in the reference image
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  width: _isPressed ? 14 : 0,
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: AppRadius.xsRadius,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavCountBadge extends StatelessWidget {
  final int count;
  final Color color;

  const _NavCountBadge({
    super.key,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final label = count > 9 ? '9+' : '$count';
    return Container(
      constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).cardColor, width: 1.4),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 9.5,
          height: 1.0,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}
