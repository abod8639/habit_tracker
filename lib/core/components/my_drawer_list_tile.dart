import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/theme/app_theme.dart';

/// Reusable tactile Neumorphic navigation tile for App Drawers and side menus.
class MyDrawerListTile extends StatefulWidget {
  final Widget? icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool isSelected;
  final Color? accentColor;
  final Widget? trailing;
  final bool showChevron;

  const MyDrawerListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.onTap,
    this.icon,
    this.isSelected = false,
    this.accentColor,
    this.trailing,
    this.showChevron = true,
  });

  @override
  State<MyDrawerListTile> createState() => _MyDrawerListTileState();
}

class _MyDrawerListTileState extends State<MyDrawerListTile>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  bool _isPressed = false;
  late final AnimationController _pressController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
      reverseDuration: const Duration(milliseconds: 140),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.975).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    if (widget.onTap == null) return;
    setState(() => _isPressed = true);
    _pressController.forward();
  }

  void _onTapCancel() {
    if (_isPressed) {
      setState(() => _isPressed = false);
      _pressController.reverse();
    }
  }

  void _onTap() {
    if (widget.onTap == null) return;
    HapticFeedback.selectionClick();
    if (_isPressed) {
      setState(() => _isPressed = false);
      _pressController.reverse();
    }
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final baseSurface = theme.cardColor;
    final activeAccent = widget.accentColor ?? colorScheme.primary;
    final isInteractive = widget.onTap != null;

    final Color surfaceColor;
    if (widget.isSelected) {
      surfaceColor = Color.alphaBlend(
        activeAccent.withValues(alpha: isDark ? 0.18 : 0.10),
        baseSurface,
      );
    } else if (_isPressed) {
      surfaceColor = Color.alphaBlend(
        colorScheme.onSurface.withValues(alpha: isDark ? 0.08 : 0.05),
        baseSurface,
      );
    } else if (_isHovered) {
      surfaceColor = Color.alphaBlend(
        colorScheme.onSurface.withValues(alpha: isDark ? 0.05 : 0.03),
        baseSurface,
      );
    } else {
      surfaceColor = theme.scaffoldBackgroundColor;
    }

    final List<BoxShadow> shadows;
    if (widget.isSelected) {
      shadows = [
        ...AppShadows.insetWell(isDark: isDark),
        ...AppShadows.bloom(
          color: activeAccent,
          isDark: isDark,
          blur: 10,
          spread: -2,
          offset: const Offset(0, 2),
        ),
      ];
    } else if (_isPressed) {
      shadows = AppShadows.buttonPressed(isDark: isDark);
    } else if (_isHovered) {
      shadows = AppShadows.subtleCard(isDark: isDark);
    } else {
      shadows = const [];
    }

    final Widget? effectiveTrailing = widget.trailing ??
        (widget.showChevron && isInteractive
            ? Icon(
                isRtl
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                size: 18,
                color: widget.isSelected
                    ? activeAccent
                    : colorScheme.onSurface.withValues(alpha: 0.35),
              )
            : null);

    return Semantics(
      button: isInteractive,
      selected: widget.isSelected,
      label: widget.title,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 3.0),
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: AppRadius.mdRadius,
              boxShadow: shadows,
              border: Border.all(
                color: widget.isSelected
                    ? activeAccent.withValues(alpha: isDark ? 0.42 : 0.32)
                    : (_isHovered || _isPressed
                        ? ThemeUtils.subtleBorderColor(
                            isDark,
                            isPressed: _isPressed,
                          )
                        : Colors.transparent),
                width: widget.isSelected ? 1.3 : 1.0,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: AppRadius.mdRadius,
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onTapDown: isInteractive ? _onTapDown : null,
                onTapCancel: isInteractive ? _onTapCancel : null,
                onTap: isInteractive ? _onTap : null,
                onHover: (hovered) {
                  if (_isHovered != hovered) {
                    setState(() => _isHovered = hovered);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 10.0,
                  ),
                  child: Row(
                    children: [
                      if (widget.icon != null) ...[
                        _IconMedallion(
                          isDark: isDark,
                          isSelected: widget.isSelected,
                          accentColor: activeAccent,
                          surfaceColor: baseSurface,
                          child: IconTheme(
                            data: IconThemeData(
                              color: widget.isSelected
                                  ? activeAccent
                                  : colorScheme.onSurface.withValues(
                                      alpha: 0.80,
                                    ),
                              size: 20,
                            ),
                            child: widget.icon!,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: widget.isSelected
                                    ? activeAccent
                                    : colorScheme.onSurface.withValues(
                                        alpha: _isHovered ? 1.0 : 0.88,
                                      ),
                                fontSize: 14.2,
                                fontWeight: widget.isSelected
                                    ? FontWeight.w700
                                    : (_isHovered
                                        ? FontWeight.w600
                                        : FontWeight.w500),
                                letterSpacing: 0.15,
                              ),
                            ),
                            if (widget.subtitle != null) ...[
                              const SizedBox(height: 1),
                              Text(
                                widget.subtitle!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 11,
                                  color: colorScheme.onSurface.withValues(
                                    alpha: 0.55,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (effectiveTrailing != null) ...[
                        const SizedBox(width: 8),
                        effectiveTrailing,
                      ],
                    ],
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

class _IconMedallion extends StatelessWidget {
  final bool isDark;
  final bool isSelected;
  final Color accentColor;
  final Color surfaceColor;
  final Widget child;

  const _IconMedallion({
    required this.isDark,
    required this.isSelected,
    required this.accentColor,
    required this.surfaceColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isSelected
            ? accentColor.withValues(alpha: isDark ? 0.18 : 0.12)
            : surfaceColor,
        border: Border.all(
          color: isSelected
              ? accentColor.withValues(alpha: 0.35)
              : ThemeUtils.subtleBorderColor(isDark),
          width: 1.0,
        ),
        boxShadow: AppShadows.dotIndicator(isDark: isDark),
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}
