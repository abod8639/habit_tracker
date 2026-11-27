import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/components/app_confirmation_dialog.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_icon_button.dart';
// import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/theme/app_theme.dart';
import 'package:habit_tracker/features/home/presentation/providers/habit_providers.dart';
import 'package:habit_tracker/features/home/presentation/widget/neumorphic_color_picker_dialog.dart';
import 'package:habit_tracker/generated/l10n.dart';

/// Clean Architecture SliverAppBar for the Home screen.
/// Switches smoothly between Normal Mode and Selection Mode with tactile actions.
class HomeAppBar extends ConsumerWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelectionMode = ref.watch(
      habitNotifierProvider.select((s) => s.isSelectionMode),
    );
    final selectedCount = ref.watch(
      habitNotifierProvider.select((s) => s.selectedHabitIds.length),
    );

    if (isSelectionMode) {
      final theme = Theme.of(context);
      final isDark = theme.brightness == Brightness.dark;
      final baseColor = theme.cardColor;
      final colorScheme = theme.colorScheme;

      final Color surfaceGradientStart = isDark
          ? (Color.lerp(baseColor, Colors.white, 0.04) ?? baseColor)
          : (Color.lerp(baseColor, Colors.white, 0.45) ?? baseColor);

      final Color surfaceGradientEnd = isDark
          ? (Color.lerp(baseColor, Colors.black, 0.15) ?? baseColor)
          : (Color.lerp(baseColor, const Color(0xFFA3B1C6), 0.08) ?? baseColor);

      return SliverAppBar(
        pinned: true,
        automaticallyImplyLeading: false,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 68,
        titleSpacing: 0,
        leadingWidth: 70,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [surfaceGradientStart, surfaceGradientEnd],
            ),
            borderRadius: AppRadius.bottom(AppRadius.button),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.07)
                  : Colors.white.withValues(alpha: 0.85),
              width: 1.2,
            ),
            boxShadow: AppShadows.subtleCard(isDark: isDark),
          ),
        ),
        leading: Center(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 16),
            child: NeumorphicIconButton.square(
              size: 46,
              svgPath: 'assets/svg/setting/setting_close.svg',
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: () =>
                  ref.read(habitNotifierProvider.notifier).clearSelection(),
            ),
          ),
        ),
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                colorScheme.primary.withValues(alpha: isDark ? 0.16 : 0.10),
                baseColor,
              ),
              borderRadius: AppRadius.badgeRadius,
              border: Border.all(
                color: colorScheme.primary.withValues(
                  alpha: isDark ? 0.30 : 0.20,
                ),
                width: 1.0,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  'assets/svg/habitstats/stat_check.svg',
                  width: 16,
                  height: 16,
                  colorFilter: ColorFilter.mode(
                    colorScheme.primary,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  S.current.itemsSelected(selectedCount),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.primary,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          Center(
            child: NeumorphicIconButton.square(
              size: 46,
              svgPath: 'assets/svg/setting/setting_palette.svg',
              iconColor: colorScheme.primary,
              tooltip: S.of(context).chooseColor,
              onPressed: () => _showColorPicker(
                context,
                ref.read(habitNotifierProvider.notifier),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Center(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 16),
              child: NeumorphicIconButton.square(
                size: 46,
                svgPath: 'assets/svg/setting/setting_delete_forever.svg',
                iconColor: colorScheme.error,
                tooltip: S.of(context).delete,
                onPressed: () => _showBatchDeleteConfirm(
                  context,
                  ref.read(habitNotifierProvider.notifier),
                  selectedCount,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return SliverAppBar(
      pinned: false,
      floating: true,
      automaticallyImplyLeading: false,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      backgroundColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: 68,
      titleSpacing: 0,
      leadingWidth: 70,
      centerTitle: true,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'HABIT MATRIX',
            style: TextStyle(
              fontSize: 11.5,
              letterSpacing: 2.4,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          // const SizedBox(height: 3),
          // Text(
          //   'Daily Persistence',
          //   style: TextStyle(
          //     fontSize: 18,
          //     fontWeight: FontWeight.bold,
          //     color: Theme.of(context).colorScheme.onSurface,
          //     letterSpacing: 0.1,
          //   ),
          // ),
        ],
      ),

      // SvgPicture.asset(
      //       'assets/svg/badges/badge_weekly_champ.svg',
      //       width: 24,
      //       height: 24,
      //     ),
      leading: Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 16),
          child: Builder(
            builder: (context) => _ThemeMenuButton(
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
        ),
      ),
      // actions: [
      //   GestureDetector(
      //     child: Padding(
      //       padding: const EdgeInsetsDirectional.only(end: 16),
      //       child: SvgPicture.asset(
      //         'assets/svg/badges/badge_weekly_champ.svg',
      //         width: 35,
      //         height: 35,
      //       ),
      //     ),

      //     onTap: () => context.push(AppRoutes.profile),
      //   ),
      //   // Center(
      //   //   child: Padding(
      //   //     padding: const EdgeInsetsDirectional.only(end: 16),
      //   //     child: NeumorphicIconButton.square(
      //   //       customShadows: AppShadows.softCard(isDark: isDark),
      //   //       size: 46,
      //   //       svgPath:  'assets/svg/badges/badge_weekly_champ.svg',
      //   //       // svgPath: 'assets/svg/home/home_trophy.svg',
      //   //       // iconColor: const Color(0xFFF59E0B),
      //   //       iconSize: 24,
      //   //       tooltip: S.of(context).drawerProfile,
      //   //       onPressed: () => context.push(AppRoutes.profile),
      //   //     ),
      //   //   ),
      //   // ),
      // ],
    );
  }

  void _showColorPicker(BuildContext context, HabitNotifier notifier) {
    showDialog(
      context: context,
      builder: (dialogContext) => NeumorphicColorPickerDialog(
        onColorSelected: (color) => notifier.updateSelectedHabitsColor(color),
      ),
    );
  }

  void _showBatchDeleteConfirm(
    BuildContext context,
    HabitNotifier notifier,
    int count,
  ) {
    AppConfirmationDialog.show(
      context: context,
      title: S.of(context).deleteSelected,
      message: S.of(context).deleteSelectedConfirm(count),
      svgPath: 'assets/svg/setting/setting_delete_forever.svg',
      confirmText: S.of(context).delete,
      cancelText: S.of(context).cancel,
      isDestructive: true,
      onConfirm: () => notifier.deleteSelectedHabits(),
    );
  }
}

class _ThemeMenuButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback onPressed;

  const _ThemeMenuButton({
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final primary = colorScheme.primary;
    final secondary = colorScheme.secondary;

    return Tooltip(
      message: tooltip,
      child: NeuSurface(
        width: 44,
        height: 44,
        padding: EdgeInsets.zero,
        borderRadius: AppRadius.mdRadius,
        accentColor: primary,
        highlighted: true,
        onTap: onPressed,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdRadius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                primary.withValues(alpha: isDark ? 0.16 : 0.10),
                secondary.withValues(alpha: isDark ? 0.08 : 0.04),
              ],
            ),
            border: Border.all(
              color: primary.withValues(alpha: isDark ? 0.35 : 0.22),
              width: 1.0,
            ),
          ),
          child: Center(
            child: ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) => LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  ThemeUtils.accentGradientStart(primary, isDark),
                  secondary,
                ],
              ).createShader(bounds),
              child: SvgPicture.asset(
                'assets/svg/home/home_menu.svg',
                width: 22,
                height: 22,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
