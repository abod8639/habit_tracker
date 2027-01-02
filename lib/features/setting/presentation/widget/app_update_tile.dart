import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/animated_setting_tile.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/features/setting/domain/entities/app_update_failure.dart';
import 'package:habit_tracker/features/setting/presentation/providers/app_update_provider.dart';
import 'package:habit_tracker/features/setting/presentation/widget/app_update_sheet.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class AppUpdateTile extends ConsumerStatefulWidget {
  final AnimationController animationController;

  const AppUpdateTile({
    super.key,
    required this.animationController,
  });

  @override
  ConsumerState<AppUpdateTile> createState() => _AppUpdateTileState();
}

class _AppUpdateTileState extends ConsumerState<AppUpdateTile> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final status = ref.read(appUpdateControllerProvider).status;
      if (status == AppUpdateStatus.idle) {
        ref
            .read(appUpdateControllerProvider.notifier)
            .checkForUpdate(silent: true);
      }
    });
  }

  Future<void> _handleTap() async {
    final state = ref.read(appUpdateControllerProvider);
    final controller = ref.read(appUpdateControllerProvider.notifier);

    if (state.hasActiveUpdate ||
        state.status == AppUpdateStatus.downloading ||
        state.status == AppUpdateStatus.verifying ||
        state.status == AppUpdateStatus.checksumMissingWarning ||
        state.status == AppUpdateStatus.awaitingInstallPermission ||
        state.status == AppUpdateStatus.readyToInstall ||
        state.status == AppUpdateStatus.installing) {
      await AppUpdateSheet.show(context);
      return;
    }

    final outcome = await controller.checkForUpdate(forceRefresh: true);
    if (!mounted) return;

    final s = S.of(context);
    final latestState = ref.read(appUpdateControllerProvider);
    switch (outcome) {
      case AppUpdateCheckOutcome.updateAvailable:
        await AppUpdateSheet.show(context);
        break;
      case AppUpdateCheckOutcome.upToDate:
        _showSnack(s.appUpdateUpToDateSnack(latestState.currentVersion));
        break;
      case AppUpdateCheckOutcome.debounced:
        _showSnack(s.appUpdateCheckDebounceMessage);
        break;
      case AppUpdateCheckOutcome.error:
        final failure = latestState.failure;
        _showSnack(_mapErrorMessage(s, failure));
        break;
      case AppUpdateCheckOutcome.busy:
        break;
    }
  }

  String _mapErrorMessage(S s, AppUpdateFailure? failure) {
    if (failure == null) return s.appUpdateServerError;
    return switch (failure.type) {
      AppUpdateErrorType.rateLimited => failure.retryAfter != null
          ? s.appUpdateRateLimitedRetryAt(
              DateFormat.Hm().format(failure.retryAfter!.toLocal()),
            )
          : s.appUpdateRateLimitedError,
      AppUpdateErrorType.noReleases => s.appUpdateNoReleasesError,
      AppUpdateErrorType.network => s.appUpdateNetworkError,
      AppUpdateErrorType.timeout => s.appUpdateTimeoutError,
      _ => s.appUpdateServerError,
    };
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appUpdateControllerProvider);
    final s = S.of(context);
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    final String title;
    final String subtitle;
    Color? textColor;
    Widget? trailing;

    switch (state.status) {
      case AppUpdateStatus.checking:
        title = s.appUpdateCheckTitle;
        subtitle = s.appUpdateCheckingSubtitle;
        trailing = SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: primaryColor,
          ),
        );
        break;

      case AppUpdateStatus.downloading:
        title = s.appUpdateDownloadingTitle;
        subtitle = s.appUpdateDownloadingSubtitle(state.progressPercent);
        textColor = primaryColor;
        trailing = _buildBadge(
          primaryColor: primaryColor,
          label: '${state.progressPercent}%',
          showDownloadIcon: false,
        );
        break;

      case AppUpdateStatus.verifying:
      case AppUpdateStatus.installing:
        title = s.appUpdateCheckTitle;
        subtitle = state.status == AppUpdateStatus.verifying
            ? s.appUpdateVerifyingMessage
            : s.appUpdateInstallingMessage;
        textColor = primaryColor;
        trailing = SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: primaryColor,
          ),
        );
        break;

      case AppUpdateStatus.readyToInstall:
      case AppUpdateStatus.checksumMissingWarning:
      case AppUpdateStatus.awaitingInstallPermission:
        title = s.appUpdateReadyToInstallTitle;
        subtitle = s.appUpdateReadyToInstallSubtitle;
        textColor = primaryColor;
        trailing = _buildBadge(
          primaryColor: primaryColor,
          label: s.appUpdateBadge,
          showDownloadIcon: true,
        );
        break;

      case AppUpdateStatus.updateAvailable:
        final info = state.updateInfo!;
        title = s.appUpdateAvailableTitle(info.latestVersion);
        subtitle = s.appUpdateAvailableSubtitle(state.currentVersion);
        textColor = primaryColor;
        trailing = _buildBadge(
          primaryColor: primaryColor,
          label: s.appUpdateBadge,
          showDownloadIcon: true,
        );
        break;

      case AppUpdateStatus.upToDate:
        title = s.appUpdateCheckTitle;
        subtitle = s.appUpdateUpToDateSubtitle(state.currentVersion);
        trailing = Icon(
          Icons.check_circle_outline_rounded,
          size: 20,
          color: primaryColor.withValues(alpha: 0.75),
        );
        break;

      case AppUpdateStatus.error:
        title = s.appUpdateCheckTitle;
        subtitle = state.hasActiveUpdate
            ? s.appUpdateAvailableSubtitle(state.currentVersion)
            : s.appUpdateCheckFailedSubtitle;
        if (state.hasActiveUpdate) {
          textColor = primaryColor;
          trailing = _buildBadge(
            primaryColor: primaryColor,
            label: s.appUpdateBadge,
            showDownloadIcon: true,
          );
        } else {
          trailing = Icon(
            Icons.refresh_rounded,
            size: 20,
            color: theme.colorScheme.error.withValues(alpha: 0.8),
          );
        }
        break;

      case AppUpdateStatus.idle:
        title = s.appUpdateCheckTitle;
        subtitle = s.appUpdateTapToCheckSubtitle(state.currentVersion);
        trailing = null;
        break;
    }

    return AnimatedSettingTile(
      animationController: widget.animationController,
      index: 9,
      svgPath: 'assets/svg/setting/setting_update.svg',
      title: title,
      subtitle: subtitle,
      textColor: textColor,
      trailing: trailing,
      onTap: state.status == AppUpdateStatus.checking ? null : _handleTap,
    );
  }

  Widget _buildBadge({
    required Color primaryColor,
    required String label,
    required bool showDownloadIcon,
  }) {
    return Container(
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
          if (showDownloadIcon) ...[
            SvgPicture.asset(
              'assets/svg/setting/setting_download.svg',
              width: 14,
              height: 14,
              colorFilter: ColorFilter.mode(primaryColor, BlendMode.srcIn),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: primaryColor,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
