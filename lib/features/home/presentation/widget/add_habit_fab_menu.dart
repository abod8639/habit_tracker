import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/theme/app_theme.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Floating speed-dial FAB anchored in the center scoop of the bottom nav bar.
///
/// Tapping the main `+` button fans out 3 selectable badge-styled actions:
/// - Left: Scan Image (`fab_scan_badge.svg`)
/// - Center (elevated): Add Habit Manually (`fab_manual_badge.svg`)
/// - Right: Generate Plan / Categories (`fab_plan_badge.svg`)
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
  late final Animation<double> _rotationAnimation;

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
    _rotationAnimation = Tween<double>(begin: 0.0, end: 0.125).animate(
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

  OverlayEntry _buildOverlayEntry() {
    return OverlayEntry(
      builder: (overlayContext) {
        final theme = Theme.of(overlayContext);
        final isDark = theme.brightness == Brightness.dark;
        final strings = S.of(overlayContext);

        return Stack(
          children: [
            // Full-screen barrier to dismiss when tapping outside
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _closeMenu,
                child: FadeTransition(
                  opacity: _backdropAnimation,
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: isDark ? 0.42 : 0.18),
                  ),
                ),
              ),
            ),

            // Anchored 3-choice curved fan above the center FAB
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.topCenter,
              followerAnchor: Alignment.bottomCenter,
              offset: const Offset(0, -14),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Material(
                  type: MaterialType.transparency,
                  child: SizedBox(
                    width: 248,
                    height: 112,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      clipBehavior: Clip.none,
                      children: [
                        // Left: Scan Image
                        Positioned(
                          left: 4,
                          bottom: 2,
                          child: _SpeedDialOption(
                            key: const ValueKey('fab_option_scan'),
                            animation: _menuController,
                            intervalStart: 0.0,
                            slideBegin: const Offset(0.55, 0.45),
                            svgPath: 'assets/svg/home/fab_scan_badge.svg',
                            label: strings.scanImage,
                            isDark: isDark,
                            surfaceColor: theme.cardColor,
                            onTap: () => _closeMenu(afterClose: widget.onScanImage),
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
                            svgPath: 'assets/svg/home/fab_manual_badge.svg',
                            label: strings.addNewHabit,
                            isDark: isDark,
                            surfaceColor: theme.cardColor,
                            onTap: () => _closeMenu(afterClose: widget.onManualAdd),
                          ),
                        ),

                        // Right: Category / Plan Generator
                        Positioned(
                          right: 4,
                          bottom: 2,
                          child: _SpeedDialOption(
                            key: const ValueKey('fab_option_plan'),
                            animation: _menuController,
                            intervalStart: 0.24,
                            slideBegin: const Offset(-0.55, 0.45),
                            svgPath: 'assets/svg/home/fab_plan_badge.svg',
                            label: strings.generatePlan,
                            isDark: isDark,
                            surfaceColor: theme.cardColor,
                            onTap: () => _closeMenu(afterClose: widget.onGeneratePlan),
                          ),
                        ),
                      ],
                    ),
                  ),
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
                    isPressed: _isPressed || _isOpen,
                  ),
                  width: 1.5,
                ),
                boxShadow: _isPressed
                    ? AppShadows.buttonPressed(isDark: isDark)
                    : AppShadows.buttonResting(isDark: isDark),
              ),
              child: Center(
                child: RotationTransition(
                  turns: _rotationAnimation,
                  child: SvgPicture.asset(
                    'assets/svg/home/home_add.svg',
                    width: 40,
                    height: 40,
                    colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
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

class _SpeedDialOption extends StatelessWidget {
  final Animation<double> animation;
  final double intervalStart;
  final Offset slideBegin;
  final String svgPath;
  final String label;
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

    final textColor = isDark ? Colors.white : const Color(0xFF1F2937);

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
            message: label,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                onTap();
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: surfaceColor,
                      border: Border.all(
                        color: ThemeUtils.subtleBorderColor(isDark),
                        width: 1.2,
                      ),
                      boxShadow: AppShadows.buttonResting(isDark: isDark),
                    ),
                    padding: const EdgeInsets.all(1),
                    child: SvgPicture.asset(
                      svgPath,
                      width:  50,
                      height: 50,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    constraints: const BoxConstraints(maxWidth: 78),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: surfaceColor.withValues(alpha: 0.94),
                      borderRadius: AppRadius.circular(10),
                      border: Border.all(
                        color: ThemeUtils.subtleBorderColor(isDark),
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
