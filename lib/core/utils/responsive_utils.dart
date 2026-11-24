import 'package:material_ui/material_ui.dart';

/// Utilities for responsive screen breakpoints and dimensions.
/// Uses [MediaQuery.maybeSizeOf] to prevent unnecessary rebuilds and
/// avoid exceptions when rendered outside an active MediaQuery context.
class ResponsiveUtils {
  ResponsiveUtils._();

  static const double phoneBreakpoint = 600.0;
  static const double desktopBreakpoint = 1000.0;

  static Size? _size(BuildContext context) => MediaQuery.maybeSizeOf(context);

  /// Returns `true` if screen width is 1000dp or wider.
  static bool isDesktop(BuildContext context) =>
      (_size(context)?.width ?? 0.0) >= desktopBreakpoint;

  /// Returns `true` if screen width is between 600dp and 1000dp.
  static bool isTablet(BuildContext context) {
    final width = _size(context)?.width ?? 0.0;
    return width >= phoneBreakpoint && width < desktopBreakpoint;
  }

  /// Returns `true` if screen width is under 600dp.
  static bool isPhone(BuildContext context) =>
      (_size(context)?.width ?? 0.0) < phoneBreakpoint;
}
