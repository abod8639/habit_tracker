import 'package:flutter/services.dart';
import 'package:habit_tracker/core/routes/app_router.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';

/// Centralized keyboard shortcut handlers across screens.
class AppKeyboardShortcuts {
  AppKeyboardShortcuts._();

  /// Handles standard screen pop shortcuts (Escape / Backspace) with error boundary defense.
  static void handlePageKey(KeyEvent event) {
    try {
      if (event.physicalKey == PhysicalKeyboardKey.numLock) {
        return;
      }
      if (event.logicalKey == LogicalKeyboardKey.escape ||
          event.logicalKey == LogicalKeyboardKey.backspace) {
        if (AppRouter.router.canPop()) {
          AppRouter.router.pop();
        }
      }
    } catch (e, st) {
      AppLogger.warning(
        'Failed to process keyboard shortcut: $e',
        tag: 'AppKeyboardShortcuts',
        error: e,
        stackTrace: st,
      );
    }
  }
}
