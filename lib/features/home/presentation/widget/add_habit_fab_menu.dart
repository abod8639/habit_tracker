import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/theme/app_theme.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Floating speed-dial FAB anchored in the center scoop of the bottom nav bar.
///
/// Tapping the main `+` button dims/blurs the backdrop, elevates a foreground
/// Dark Neumorphic close (`×`) button above the scrim, and fans out 3
/// consistently styled circular Neumorphic actions:
/// - Left: Scan Image (`home_scanner.svg`)
/// - Center (elevated): Add Habit Manually (`setting_edit.svg`)
/// - Right: Generate Plan / Categories (`setting_widgets.svg`)
class AddHabitFabMenu extends StatefulWidget {
  final double size;
  final Color primaryColor;
  final bool isDark;
  final VoidCallback onManualAdd;
  final VoidCallback onGeneratePlan;
  final VoidCallback onScanImage;

  const AddHabitFabMenu({
    super.key,
    required this.size,
    required this.primaryColor,
    required this.isDark,
    required this.onManualAdd,
    required this.onGeneratePlan,
    required this.onScanImage,
  });

  @override
  State<AddHabitFabMenu> createState() => _AddHabitFabMenuState();
}

class _AddHabitFabMenuState extends State<AddHabitFabMenu>
    with TickerProviderStateMixin {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  late final AnimationController _pressController;
  late final Animation<double> _pressScaleAnimation;

  late final AnimationController _menuController;
  late final Animation<double> _backdropAnimation;
  late final Animation<double> _closeScaleAnimation;

  bool _isPressed = false;
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
    );
    _pressScaleAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeOutCubic),
    );

    _menuController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      reverseDuration: const Duration(milliseconds: 180),
    );
    _backdropAnimation = CurvedAnimation(
      parent: _menuController,
      curve: Curves.easeOut,
    );
    _closeScaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _menuController, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _removeOverlay();
    _pressController.dispose();
    _menuController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    setState(() => _isPressed = true);
    _pressController.forward();
    HapticFeedback.lightImpact();
  }

  void _onTapUp(TapUpDetails _) {
    setState(() => _isPressed = false);
    _pressController.reverse();
    _toggleMenu();
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
    _pressController.reverse();
  }

  void _toggleMenu() {
    if (_isOpen) {
      _closeMenu();
    } else {
      _openMenu();
    }
  }

  void _openMenu() {
    if (_isOpen) return;
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    setState(() => _isOpen = true);
    _overlayEntry = _buildOverlayEntry();
    overlay.insert(_overlayEntry!);
    _menuController.forward(from: 0.0);
  }

  Future<void> _closeMenu({VoidCallback? afterClose}) async {
    if (!_isOpen) {
      afterClose?.call();
      return;
    }

    if (mounted) {
      setState(() => _isOpen = false);
    }
    await _menuController.reverse();
    _removeOverlay();
    afterClose?.call();
  }

  void _removeOverlay() {
    final entry = _overlayEntry;
    if (entry != null) {
      if (entry.mounted) {
        entry.remove();
      }
      _overlayEntry = null;
    }
  }

  static String _cleanLabel(String raw) {
    return raw.replaceAll(RegExp(r'(\.\.\.|…)+$'), '').trim();
  }

  OverlayEntry _buildOverlayEntry() {
    return OverlayEntry(
      builder: (overlayContext) {
        final theme = Theme.of(overlayContext);
        final isDark = theme.brightness == Brightness.dark;
        final strings = S.of(overlayContext);

        final scanAccent = isDark
            ? const Color(0xFF38BDF8)
            : const Color(0xFF0284C7);
        final manualAccent = isDark
            ? const Color(0xFF34D399)
            : const Color(0xFF059669);
        final planAccent = isDark
            ? const Color(0xFFA78BFA)
            : const Color(0xFF7C3AED);

        return Stack(
          children: [
            // Full-screen blurred + deeply dimmed barrier so background text never bleeds through
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _closeMenu,
                child: AnimatedBuilder(
                  animation: _backdropAnimation,
                  builder: (context, _) {
                    final progress = _backdropAnimation.value.clamp(0.0, 1.0);
                    final scrim = ColoredBox(
                      color: Colors.black.withValues(
                        alpha: (isDark ? 0.68 : 0.38) * progress,
                      ),
                    );
                    if (progress <= 0.02) {
                      return scrim;
                    }
                    final sigma = 6.0 * progress;
                    return BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                      child: scrim,
                    );
                  },
                ),
              ),
            ),

            // Anchored 3-choice arched fan above the center FAB
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.topCenter,
              followerAnchor: Alignment.bottomCenter,
              offset: const Offset(0, -16),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Material(
                  type: MaterialType.transparency,
                  child: SizedBox(
                    width: 304,
                    height: 122,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      clipBehavior: Clip.none,
                      children: [
                        // Left: Scan Image
                        Positioned(
                          left: 0,
                          bottom: 2,
                          child: _SpeedDialOption(
                            key: const ValueKey('fab_option_scan'),
                            animation: _menuController,
                            intervalStart: 0.0,
                            slideBegin: const Offset(0.55, 0.45),
                            svgPath: 'assets/svg/home/home_scanner.svg',
                            label: _cleanLabel(strings.scanImage),
                            tooltip: strings.scanImage,
                            accentColor: scanAccent,
                            isDark: isDark,
                            surfaceColor: theme.cardColor,
                            onTap: () =>
                                _closeMenu(afterClose: widget.onScanImage),
                          ),
                        ),

                        // Center (elevated): Add Habit Manually
                        Positioned(
                          bottom: 24,
                          child: _SpeedDialOption(
                            key: const ValueKey('fab_option_manual'),
                            animation: _menuController,
                            intervalStart: 0.12,
                            slideBegin: const Offset(0.0, 0.55),
                            svgPath: 'assets/svg/setting/setting_edit.svg',
                            label: _cleanLabel(strings.addNewHabit),
                            tooltip: strings.addNewHabit,
                            accentColor: manualAccent,
                            isDark: isDark,
                            surfaceColor: theme.cardColor,
                            onTap: () =>
                                _closeMenu(afterClose: widget.onManualAdd),
                          ),
                        ),

                        // Right: Category / Plan Generator
                        Positioned(
                          right: 0,
                          bottom: 2,
                          child: _SpeedDialOption(
                            key: const ValueKey('fab_option_plan'),
                            animation: _menuController,
                            intervalStart: 0.24,
                            slideBegin: const Offset(-0.55, 0.45),
                            svgPath: 'assets/svg/setting/setting_widgets.svg',
                            label: _cleanLabel(strings.generatePlan),
                            tooltip: strings.generatePlan,
                            accentColor: planAccent,
                            isDark: isDark,
                            surfaceColor: theme.cardColor,
                            onTap: () =>
                                _closeMenu(afterClose: widget.onGeneratePlan),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Elevated foreground Close (×) button rendered ABOVE the scrim so it keeps crisp Neumorphic depth
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.center,
              followerAnchor: Alignment.center,
              child: ScaleTransition(
                scale: _closeScaleAnimation,
                child: _ForegroundCloseFab(
                  key: const ValueKey('fab_foreground_close'),
                  size: widget.size,
                  surfaceColor: theme.cardColor,
                  accentColor: widget.primaryColor,
                  isDark: isDark,
                  tooltip: MaterialLocalizations.of(
                    overlayContext,
                  ).closeButtonTooltip,
                  onTap: _closeMenu,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final primaryColor = widget.primaryColor;
    final gradientStart = ThemeUtils.accentGradientStart(primaryColor, isDark);
    final gradientEnd = ThemeUtils.accentGradientEnd(primaryColor, isDark);
    final iconColor = ThemeUtils.getContrastColor(primaryColor);

    final tooltipMessage = _isOpen
        ? MaterialLocalizations.of(context).closeButtonTooltip
        : S.of(context).addNewHabit;

    return CompositedTransformTarget(
      link: _layerLink,
      child: ScaleTransition(
        scale: _pressScaleAnimation,
        child: Tooltip(
          message: tooltipMessage,
          child: GestureDetector(
            onTapDown: _onTapDown,
            onTapUp: _onTapUp,
            onTapCancel: _onTapCancel,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _isPressed
                      ? [gradientEnd, gradientStart]
                      : [gradientStart, gradientEnd],
                ),
                border: Border.all(
                  color: ThemeUtils.subtleBorderColor(
                    isDark,
                    isPressed: _isPressed,
                  ),
                  width: 1.5,
                ),
                boxShadow: _isPressed
                    ? AppShadows.buttonPressed(isDark: isDark)
                    : AppShadows.buttonResting(isDark: isDark),
              ),
              child: _isOpen
                  ? const SizedBox.shrink()
                  : Center(
                      child: SvgPicture.asset(
                        'assets/svg/home/home_add.svg',
                        width: 30,
                        height: 30,
                        colorFilter: ColorFilter.mode(
                          iconColor,
                          BlendMode.srcIn,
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

class _ForegroundCloseFab extends StatelessWidget {
  final double size;
  final Color surfaceColor;
  final Color accentColor;
  final bool isDark;
  final String tooltip;
  final VoidCallback onTap;

  const _ForegroundCloseFab({
    super.key,
    required this.size,
    required this.surfaceColor,
    required this.accentColor,
    required this.isDark,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final topColor = isDark
        ? (Color.lerp(surfaceColor, Colors.white, 0.11) ?? surfaceColor)
        : (Color.lerp(surfaceColor, Colors.white, 0.70) ?? surfaceColor);
    final bottomColor = isDark
        ? (Color.lerp(surfaceColor, Colors.black, 0.28) ?? surfaceColor)
        : (Color.lerp(surfaceColor, const Color(0xFFA3B1C6), 0.18) ??
            surfaceColor);
    final iconColor = isDark ? Colors.white : const Color(0xFF1F2937);

    return Tooltip(
      message: tooltip,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          customBorder: const CircleBorder(),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [topColor, bottomColor],
              ),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.22)
                    : Colors.white.withValues(alpha: 0.90),
                width: 1.5,
              ),
              boxShadow: [
                ...AppShadows.buttonResting(isDark: isDark),
                ...AppShadows.bloom(
                  color: accentColor,
                  isDark: isDark,
                  blur: 14,
                  spread: -2,
                ),
              ],
            ),
            child: Center(
              child: SvgPicture.asset(
                'assets/svg/setting/setting_close.svg',
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpeedDialOption extends StatelessWidget {
  final Animation<double> animation;
  final double intervalStart;
  final Offset slideBegin;
  final String svgPath;
  final String label;
  final String tooltip;
  final Color accentColor;
  final bool isDark;
  final Color surfaceColor;
  final VoidCallback onTap;

  const _SpeedDialOption({
    super.key,
    required this.animation,
    required this.intervalStart,
    required this.slideBegin,
    required this.svgPath,
    required this.label,
    required this.tooltip,
    required this.accentColor,
    required this.isDark,
    required this.surfaceColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Interval(intervalStart, 1.0, curve: Curves.easeOutBack),
      reverseCurve: Curves.easeIn,
    );

    final circleTop = Color.lerp(
      surfaceColor,
      accentColor,
      // isDark ? 0.22 : 0.15,
      isDark ? 0.30 : 0.20,
    )!;
    final circleBottom = Color.lerp(
      isDark
          ? (Color.lerp(surfaceColor, Colors.black, 0.22) ?? surfaceColor)
          : surfaceColor,
      accentColor,
      // isDark ? 0.08 : 0.06,
      isDark ? 0.13 : 0.08,
    )!;
    final labelBg = Color.lerp(
      isDark
          // ? (Color.lerp(surfaceColor, Colors.black, 0.14) ?? surfaceColor)
          ? (Color.lerp(surfaceColor, Colors.black, 0.12) ?? surfaceColor)
          : surfaceColor,
      accentColor,
      // isDark ? 0.14 : 0.08,
      isDark ? 0.18 : 0.11,
    )!;
    final textColor = isDark
        ? Colors.white.withValues(alpha: 0.92)
        : const Color(0xFF1F2937);

    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
        scale: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: slideBegin,
            end: Offset.zero,
          ).animate(curved),
          child: Tooltip(
            message: tooltip,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                onTap();
              },
              child: SizedBox(
                width: 96,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [circleTop, circleBottom],
                        ),
                        border: Border.all(
                          color: accentColor.withValues(
                            alpha: isDark ? 0.42 : 0.34,
                          ),
                          width: 1.4,
                        ),
                        boxShadow: [
                          ...AppShadows.buttonResting(isDark: isDark),
                          ...AppShadows.bloom(
                            color: accentColor,
                            isDark: isDark,
                            blur: 10,
                            spread: -3,
                          ),
                        ],
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          svgPath,
                          width: 24,
                          height: 24,
                          colorFilter: ColorFilter.mode(
                            accentColor,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 94,
                      height: 26,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: labelBg.withValues(alpha: 0.96),
                        borderRadius: AppRadius.circular(13),
                        border: Border.all(
                          color: accentColor.withValues(
                            alpha: isDark ? 0.28 : 0.22,
                          ),
                          width: 1.0,
                        ),
                        boxShadow: AppShadows.subtleCard(isDark: isDark),
                      ),
                      alignment: Alignment.center,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: textColor,
                                letterSpacing: 0.1,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
