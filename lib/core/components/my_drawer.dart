import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/guards/ai_guard.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/theme/app_theme.dart';
import 'package:habit_tracker/core/utils/responsive_utils.dart';
import 'package:habit_tracker/features/home/presentation/utils/habit_image_scan_helper.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'my_drawer_list_tile.dart';

/// Main application navigation drawer styled with Neumorphic surfaces,
/// unified badge icons, grouped sections, and active-route highlighting.
class MyDrawer extends StatelessWidget {
  final int pendingFriendRequestsCount;
  final int pendingDuelsCount;

  const MyDrawer({
    super.key,
    this.pendingFriendRequestsCount = 0,
    this.pendingDuelsCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final drawerWidth = ResponsiveUtils.isPhone(context)
        ? math.min(screenWidth * 0.80, 292.0)
        : 320.0;

    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final outerBorderRadius = isRtl
        ? AppRadius.left(AppRadius.card)
        : AppRadius.right(AppRadius.card);

    return Drawer(
      width: drawerWidth,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(borderRadius: outerBorderRadius),
      child: SafeArea(
        child: DrawerList(
          pendingFriendRequestsCount: pendingFriendRequestsCount,
          pendingDuelsCount: pendingDuelsCount,
        ),
      ),
    );
  }
}

class DrawerList extends StatefulWidget {
  final int pendingFriendRequestsCount;
  final int pendingDuelsCount;

  const DrawerList({
    super.key,
    this.pendingFriendRequestsCount = 0,
    this.pendingDuelsCount = 0,
  });

  @override
  State<DrawerList> createState() => _DrawerListState();
}

class _DrawerListState extends State<DrawerList> {
  bool _isScanning = false;

  String? _currentLocation(BuildContext context) {
    try {
      return GoRouterState.of(context).matchedLocation;
    } catch (_) {
      return ModalRoute.of(context)?.settings.name;
    }
  }

  void _navigateTo(String route, {bool guardWithAi = false}) {
    final navigator = Navigator.of(context);
    void performPush() {
      if (navigator.canPop()) {
        navigator.pop();
      }
      try {
        context.push(route);
      } catch (_) {
        // Allows graceful behavior in isolated widget tests without GoRouter.
      }
    }

    if (guardWithAi) {
      AiGuard.protect(context, onValid: performPush);
    } else {
      performPush();
    }
  }

  void _handleScanImage() {
    if (!mounted || _isScanning) return;
    final navigator = Navigator.of(context);
    HabitImageScanHelper.show(
      context,
      showLoadingDialog: false,
      onScanningChanged: (isScanning) {
        if (mounted) {
          setState(() => _isScanning = isScanning);
        }
      },
      onSuccessBeforeDialog: () {
        if (navigator.mounted && navigator.canPop()) {
          navigator.pop();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final colors = context.appColors;
    final colorScheme = context.colorScheme;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final currentRoute = _currentLocation(context);

    final progressItems = [
      _DrawerItemConfig(
        route: AppRoutes.stats,
        svgPath: 'assets/svg/home/nav_stats_badge.svg',
        title: strings.drawerReat,
        accentColor: colors.drawerStatsIcon,
      ),
      _DrawerItemConfig(
        route: AppRoutes.leaderboard,
        svgPath: 'assets/svg/home/nav_leaderboard_badge.svg',
        title: strings.drawerTopTenRank,
        accentColor: const Color(0xFFF59E0B),
        primaryBadgeCount: widget.pendingFriendRequestsCount,
        primaryBadgeColor: colors.danger,
        secondaryBadgeCount: widget.pendingDuelsCount,
        secondaryBadgeColor: AppColors.duelPink,
      ),
    ];

    final aiItems = [
      _DrawerItemConfig(
        route: AppRoutes.aiCoach,
        svgPath: 'assets/svg/home/nav_ai_coach_badge.svg',
        title: strings.aiCoach,
        accentColor: colors.drawerAiIcon,
        guardWithAi: true,
        isAiFeature: true,
      ),
      _DrawerItemConfig(
        route: AppRoutes.categorySelection,
        svgPath: 'assets/svg/home/fab_plan_badge.svg',
        title: strings.generatePlan,
        accentColor: colors.drawerAiIcon,
        guardWithAi: true,
        isAiFeature: true,
      ),
    ];

    final appItems = [
      _DrawerItemConfig(
        route: AppRoutes.theme,
        svgPath: 'assets/svg/home/drawer_theme_badge.svg',
        title: strings.drawerTheme,
        accentColor: colorScheme.primary,
      ),
      _DrawerItemConfig(
        route: AppRoutes.settings,
        svgPath: 'assets/svg/home/nav_settings_badge.svg',
        title: strings.drawerSetting,
        accentColor: colors.drawerSettingsIcon,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.only(top: 10, bottom: 20),
      children: [
        _DrawerProfileHeader(
          title: strings.drawerProfile,
          subtitle: isAr
              ? 'ملفك الشخصي والأوسمة والسلسلة'
              : 'Profile, badges & streak',
          isSelected: currentRoute == AppRoutes.profile,
          onTap: () => _navigateTo(AppRoutes.profile),
        ),
        const SizedBox(height: 10),

        _DrawerSectionLabel(title: isAr ? 'التقدم والمنافسة' : 'PROGRESS'),
        for (final item in progressItems)
          _buildConfigTile(item, currentRoute: currentRoute),

        const SizedBox(height: 10),
        _DrawerSectionLabel(title: isAr ? 'أدوات الذكاء' : 'SMART TOOLS'),
        for (final item in aiItems)
          _buildConfigTile(item, currentRoute: currentRoute),
        MyDrawerListTile(
          key: const ValueKey('drawer_tile_scan'),
          icon: _isScanning
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: colorScheme.primary,
                  ),
                )
              : SvgPicture.asset(
                  'assets/svg/home/fab_scan_badge.svg',
                  width: 28,
                  height: 28,
                ),
          title: strings.scanImage,
          accentColor: colors.drawerScanIcon,
          trailing: _AiPillBadge(color: colors.drawerAiIcon),
          onTap: _isScanning ? null : _handleScanImage,
        ),

        const SizedBox(height: 10),
        _DrawerSectionLabel(title: isAr ? 'التخصيص' : 'PREFERENCES'),
        for (final item in appItems)
          _buildConfigTile(item, currentRoute: currentRoute),
      ],
    );
  }

  Widget _buildConfigTile(
    _DrawerItemConfig item, {
    required String? currentRoute,
  }) {
    return MyDrawerListTile(
      key: ValueKey('drawer_tile_${item.route}'),
      icon: SvgPicture.asset(
        item.svgPath,
        width: 28,
        height: 28,
      ),
      title: item.title,
      isSelected: currentRoute == item.route,
      accentColor: item.accentColor,
      trailing: item.isAiFeature
          ? _AiPillBadge(color: item.accentColor)
          : ((item.primaryBadgeCount > 0 || item.secondaryBadgeCount > 0)
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (item.primaryBadgeCount > 0)
                        _DrawerCountBadge(
                          key: const ValueKey('drawer_badge_friend_requests'),
                          count: item.primaryBadgeCount,
                          color:
                              item.primaryBadgeColor ?? context.appColors.danger,
                        ),
                      if (item.primaryBadgeCount > 0 &&
                          item.secondaryBadgeCount > 0)
                        const SizedBox(width: 4),
                      if (item.secondaryBadgeCount > 0)
                        _DrawerCountBadge(
                          key: const ValueKey('drawer_badge_duels'),
                          count: item.secondaryBadgeCount,
                          color: item.secondaryBadgeColor ?? AppColors.duelPink,
                        ),
                    ],
                  )
                : null),
      onTap: () => _navigateTo(
        item.route,
        guardWithAi: item.guardWithAi,
      ),
    );
  }
}

class _DrawerItemConfig {
  final String route;
  final String svgPath;
  final String title;
  final Color accentColor;
  final bool guardWithAi;
  final bool isAiFeature;
  final int primaryBadgeCount;
  final Color? primaryBadgeColor;
  final int secondaryBadgeCount;
  final Color? secondaryBadgeColor;

  const _DrawerItemConfig({
    required this.route,
    required this.svgPath,
    required this.title,
    required this.accentColor,
    this.guardWithAi = false,
    this.isAiFeature = false,
    this.primaryBadgeCount = 0,
    this.primaryBadgeColor,
    this.secondaryBadgeCount = 0,
    this.secondaryBadgeColor,
  });
}

class _DrawerProfileHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _DrawerProfileHeader({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final start = Color.lerp(
      theme.cardColor,
      primaryColor,
      isDark ? 0.16 : 0.08,
    )!;
    final end = theme.cardColor;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: AppRadius.lgRadius,
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [start, end],
              ),
              borderRadius: AppRadius.lgRadius,
              border: Border.all(
                color: isSelected
                    ? primaryColor.withValues(alpha: 0.45)
                    : ThemeUtils.subtleBorderColor(isDark),
                width: isSelected ? 1.4 : 1.0,
              ),
              boxShadow: AppShadows.subtleCard(isDark: isDark),
            ),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.scaffoldBackgroundColor,
                    border: Border.all(
                      color: primaryColor.withValues(alpha: 0.30),
                      width: 1.2,
                    ),
                    boxShadow: AppShadows.dotIndicator(isDark: isDark),
                  ),
                  child: SvgPicture.asset(
                    'assets/svg/badges/badge_weekly_champ.svg',
                    width: 38,
                    height: 38,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? primaryColor
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 11.2,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.62,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isRtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  size: 20,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawerSectionLabel extends StatelessWidget {
  final String title;

  const _DrawerSectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface.withValues(
      alpha: 0.48,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 4),
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: color,
        ),
      ),
    );
  }
}

class _AiPillBadge extends StatelessWidget {
  final Color color;

  const _AiPillBadge({required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.12),
        borderRadius: AppRadius.circular(10),
        border: Border.all(
          color: color.withValues(alpha: 0.35),
          width: 0.8,
        ),
      ),
      child: Text(
        'AI',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
          color: color,
        ),
      ),
    );
  }
}

class _DrawerCountBadge extends StatelessWidget {
  final int count;
  final Color color;

  const _DrawerCountBadge({
    super.key,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final label = count > 9 ? '9+' : '$count';
    return Container(
      constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10.5,
          height: 1.0,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}
