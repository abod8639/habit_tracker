import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/guards/ai_guard.dart';
import 'package:habit_tracker/core/services/gemini_service.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/home/presentation/widget/habit_confirmation_dialog.dart';
import 'package:habit_tracker/features/home/presentation/widget/image_scanner_bottom_sheet.dart';
import 'package:habit_tracker/generated/l10n.dart';

/// Coordinates the AI image-to-habit scanning flow across entry points
/// (bottom navigation bar speed-dial and navigation drawer).
class HabitImageScanHelper {
  HabitImageScanHelper._();

  /// Opens [ImageScannerBottomSheet] after verifying [AiGuard] access, extracts
  /// habits from the chosen image via [GeminiService], and presents
  /// [HabitConfirmationDialog] on completion.
  static void show(
    BuildContext context, {
    ValueChanged<bool>? onScanningChanged,
    VoidCallback? onSuccessBeforeDialog,
    bool showLoadingDialog = true,
  }) {
    AiGuard.protect(
      context,
      onValid: () => _openScannerSheet(
        context,
        onScanningChanged: onScanningChanged,
        onSuccessBeforeDialog: onSuccessBeforeDialog,
        showLoadingDialog: showLoadingDialog,
      ),
    );
  }

  static void _openScannerSheet(
    BuildContext context, {
    ValueChanged<bool>? onScanningChanged,
    VoidCallback? onSuccessBeforeDialog,
    required bool showLoadingDialog,
  }) {
    if (!context.mounted) return;

    final rootNavigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.of(context);
    final errorColor = Theme.of(context).colorScheme.error;
    final fallbackErrorMessage = S.of(context).somethingWentWrong;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ImageScannerBottomSheet(
        onImageSelected: (image) async {
          onScanningChanged?.call(true);
          var isLoadingOpen = false;

          if (showLoadingDialog && rootNavigator.mounted) {
            isLoadingOpen = true;
            showDialog<void>(
              context: rootNavigator.context,
              barrierDismissible: false,
              useRootNavigator: true,
              builder: (_) => const PopScope(
                canPop: false,
                child: Center(
                  child: Card(
                    shape: CircleBorder(),
                    child: Padding(
                      padding: EdgeInsets.all(18),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                ),
              ),
            );
          }

          try {
            final habits = await GeminiService().extractHabitsFromImage(image);

            if (isLoadingOpen && rootNavigator.mounted) {
              rootNavigator.pop();
              isLoadingOpen = false;
            }

            onScanningChanged?.call(false);
            onSuccessBeforeDialog?.call();

            if (rootNavigator.mounted) {
              showDialog<void>(
                context: rootNavigator.context,
                useRootNavigator: true,
                builder: (_) =>
                    HabitConfirmationDialog(extractedHabits: habits),
              );
            }
          } catch (e, stackTrace) {
            if (isLoadingOpen && rootNavigator.mounted) {
              rootNavigator.pop();
              isLoadingOpen = false;
            }

            onScanningChanged?.call(false);
            AppLogger.error(
              'Failed to extract habits from image: $e',
              tag: 'HabitImageScanHelper',
              error: e,
              stackTrace: stackTrace,
            );

            if (messenger.mounted) {
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    kReleaseMode ? fallbackErrorMessage : 'Error: $e',
                  ),
                  backgroundColor: errorColor,
                ),
              );
            }
          }
        },
      ),
    );
  }
}
