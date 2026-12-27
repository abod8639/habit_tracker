import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/components/animated_setting_tile.dart';
import 'package:habit_tracker/core/components/app_confirmation_dialog.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/setting/presentation/providers/app_update_provider.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:url_launcher/url_launcher.dart';

class AppUpdateTile extends ConsumerWidget {
  final AnimationController animationController;

  const AppUpdateTile({
    super.key,
    required this.animationController,
  });

  Future<void> _handleUpdateTap(
    BuildContext context,
    String latestVersion,
    String currentVersion,
    String downloadUrl,
    String releaseUrl,
  ) async {
    final s = S.of(context);

    final confirmed = await AppConfirmationDialog.show(
      context: context,
      title: s.appUpdateDialogTitle,
      message: s.appUpdateDialogMessage(latestVersion, currentVersion),
      confirmText: s.appUpdateDownloadButton,
      cancelText: s.appUpdateLaterButton,
      svgPath: 'assets/svg/setting/setting_update.svg',
    );

    if (confirmed == true) {
      final targetUrl = downloadUrl.isNotEmpty ? downloadUrl : releaseUrl;
      final uri = Uri.tryParse(targetUrl);
      if (uri != null) {
        try {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } catch (e, stack) {
          AppLogger.warning(
            'Could not launch $targetUrl',
            tag: 'AppUpdateTile',
            error: e,
            stackTrace: stack,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final updateAsync = ref.watch(appUpdateInfoProvider);

    return updateAsync.when(
      data: (updateInfo) {
        if (updateInfo == null || !updateInfo.hasUpdate) {
          return const SizedBox.shrink();
        }

        final s = S.of(context);
        final theme = Theme.of(context);
        final primaryColor = theme.primaryColor;

        return AnimatedSettingTile(
          animationController: animationController,
          index: 14,
          svgPath: 'assets/svg/setting/setting_update.svg',
          title: s.appUpdateAvailableTitle(updateInfo.latestVersion),
          subtitle: s.appUpdateAvailableSubtitle(updateInfo.currentVersion),
          textColor: primaryColor,
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.15),
              borderRadius: AppRadius.pillRadius,
              border: Border.all(
                color: primaryColor.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  'assets/svg/setting/setting_download.svg',
                  width: 15,
                  height: 15,
                  colorFilter: ColorFilter.mode(primaryColor, BlendMode.srcIn),
                ),
                const SizedBox(width: 4),
                Text(
                  s.appUpdateBadge,
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          onTap: () => _handleUpdateTap(
            context,
            updateInfo.latestVersion,
            updateInfo.currentVersion,
            updateInfo.downloadUrl,
            updateInfo.releaseUrl,
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (error, stackTrace) => const SizedBox.shrink(),
    );
  }
}
