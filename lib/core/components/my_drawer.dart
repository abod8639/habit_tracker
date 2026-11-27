import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:habit_tracker/core/guards/ai_guard.dart';
import 'package:habit_tracker/core/theme/app_theme.dart';
import 'package:habit_tracker/features/home/presentation/utils/habit_image_scan_helper.dart';
import 'my_drawer_list_tile.dart';

import 'package:habit_tracker/core/utils/responsive_utils.dart';

class MyDrawer extends StatelessWidget {
  const MyDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: ResponsiveUtils.isPhone(context) ? 200 : 300,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: const DrawerList(),
    );
  }
}

class DrawerList extends StatefulWidget {
  const DrawerList({super.key});

  @override
  State<DrawerList> createState() => _DrawerListState();
}

class _DrawerListState extends State<DrawerList> {
  bool _isScanning = false;

  void _handleScanImage() {
    if (!mounted) return;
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
    final colors = context.appColors;
    final colorScheme = context.colorScheme;

    return ListView(
      children: [
        const SizedBox(height: 20),
        MyDrawerListTile(
          icon: SvgPicture.asset(
            'assets/svg/badges/badge_weekly_champ.svg',
            width: 24,
            height: 24,
          ),
          onTap: () {
            Navigator.of(context).pop();
            context.push(AppRoutes.profile);
          },
          title: S.current.drawerProfile,
        ),
        MyDrawerListTile(
          icon: const Icon(
            color: Color(0xFF06B6D4),
            Icons.leaderboard_rounded,
          ),
          onTap: () {
            Navigator.of(context).pop();
            context.push(AppRoutes.leaderboard);
          },
          title: S.current.drawerTopTenRank,
        ),
        MyDrawerListTile(
          icon: _isScanning
              ? SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colorScheme.primary,
                  ),
                )
              : Icon(
                  color: colors.drawerScanIcon,
                  Icons.document_scanner_rounded,
                ),
          onTap: _isScanning ? null : _handleScanImage,
          title: S.current.scanImage,
        ),

        MyDrawerListTile(
          icon: Icon(color: colors.drawerStatsIcon, Icons.auto_graph_sharp),
          onTap: () {
            Navigator.of(context).pop();
            context.push(AppRoutes.stats);
          },
          title: S.current.drawerReat,
        ),

        MyDrawerListTile(
          icon: Icon(
            color: colorScheme.primary,
            Icons.color_lens_outlined,
          ),
          onTap: () {
            Navigator.of(context).pop();
            context.push(AppRoutes.theme);
          },
          title: S.current.drawerTheme,
        ),

        // MyDrawerListTile(
        //   icon: Icon(color: colors.drawerAiIcon, Icons.auto_awesome_rounded),
        //   onTap: () {
        //     final navigator = Navigator.of(context);
        //     final router = GoRouter.of(context);
        //     AiGuard.protect(
        //       context,
        //       onValid: () {
        //         navigator.pop();
        //         router.push(AppRoutes.categorySelection);
        //       },
        //     );
        //   },
        //   title: S.current.generatePlan,
        // ),
        MyDrawerListTile(
          icon: Icon(color: colors.drawerAiIcon, Icons.psychology),
          onTap: () {
            final navigator = Navigator.of(context);
            final router = GoRouter.of(context);
            AiGuard.protect(
              context,
              onValid: () {
                navigator.pop();
                router.push(AppRoutes.aiCoach);
              },
            );
          },
          title: S.current.aiCoach,
        ),
        MyDrawerListTile(
          icon: Icon(color: colors.drawerAiIcon, Icons.auto_awesome_outlined),
          onTap: () {
            final navigator = Navigator.of(context);
            final router = GoRouter.of(context);
            AiGuard.protect(
              context,
              onValid: () {
                navigator.pop();
                router.push(AppRoutes.categorySelection);
              },
            );
          },
          title: Localizations.localeOf(context).languageCode == "ar"
              ? "الخطة"
              : "Plan",
        ),
        MyDrawerListTile(
          icon: Icon(color: colors.drawerSettingsIcon, Icons.settings),
          onTap: () {
            Navigator.of(context).pop();
            context.push(AppRoutes.settings);
          },
          title: S.current.drawerSetting,
        ),
      ],
    );
  }
}
