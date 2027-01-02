import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/app_confirmation_dialog.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/features/setting/domain/entities/app_update_failure.dart';
import 'package:habit_tracker/features/setting/presentation/providers/app_update_provider.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class AppUpdateSheet extends ConsumerStatefulWidget {
  const AppUpdateSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AppUpdateSheet(),
    );
  }

  @override
  ConsumerState<AppUpdateSheet> createState() => _AppUpdateSheetState();
}

class _AppUpdateSheetState extends ConsumerState<AppUpdateSheet>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      ref.read(appUpdateControllerProvider.notifier).onResumedFromPermissionSettings();
    }
  }

  Future<bool> _handleCloseAttempt(AppUpdateState state) async {
    if (state.status == AppUpdateStatus.verifying ||
        state.status == AppUpdateStatus.installing) {
      return false;
    }
    if (state.status == AppUpdateStatus.downloading) {
      final s = S.of(context);
      final confirm = await AppConfirmationDialog.show(
        context: context,
        title: s.appUpdateCancelButton,
        message: s.appUpdateCloseWarning,
        confirmText: s.appUpdateCancelButton,
        cancelText: s.appUpdateLaterButton,
        svgPath: 'assets/svg/setting/setting_update.svg',
      );
      if (confirm == true) {
        await ref.read(appUpdateControllerProvider.notifier).cancelDownload();
        return true;
      }
      return false;
    }
    return true;
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 MB';
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  String _resolveFailureMessage(BuildContext context, AppUpdateFailure failure) {
    final s = S.of(context);
    return switch (failure.type) {
      AppUpdateErrorType.checksumMismatch => s.appUpdateChecksumMismatchError,
      AppUpdateErrorType.fileNotFound => s.appUpdateFileMissingError,
      AppUpdateErrorType.signatureMismatch => s.appUpdateSignatureMismatchError,
      AppUpdateErrorType.packageMismatch => s.appUpdatePackageMismatchError,
      AppUpdateErrorType.invalidApk => s.appUpdateInvalidApkError,
      AppUpdateErrorType.diskSpace => s.appUpdateDiskSpaceError,
      AppUpdateErrorType.noReleases => s.appUpdateNoReleasesError,
      AppUpdateErrorType.network => s.appUpdateNetworkError,
      AppUpdateErrorType.timeout => s.appUpdateTimeoutError,
      AppUpdateErrorType.rateLimited => failure.retryAfter != null
          ? s.appUpdateRateLimitedRetryAt(
              DateFormat.Hm().format(failure.retryAfter!.toLocal()),
            )
          : s.appUpdateRateLimitedError,
      AppUpdateErrorType.server => s.appUpdateServerError,
      _ => failure.message.isNotEmpty ? failure.message : s.appUpdateServerError,
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appUpdateControllerProvider);
    final controller = ref.read(appUpdateControllerProvider.notifier);
    final platform = ref.watch(appUpdatePlatformServiceProvider);
    final s = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final info = state.updateInfo;

    final canPopNormally =
        state.status != AppUpdateStatus.verifying &&
        state.status != AppUpdateStatus.installing &&
        state.status != AppUpdateStatus.downloading;

    final sizeLabel = info?.apkSizeBytes != null && info!.apkSizeBytes! > 0
        ? _formatBytes(info.apkSizeBytes!)
        : null;

    return PopScope(
      canPop: canPopNormally,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _handleCloseAttempt(state);
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: SafeArea(
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.82,
          ),
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: AppRadius.cardRadius,
            boxShadow: AppShadows.softCard(isDark: isDark),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.white.withValues(alpha: 0.8),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: colorScheme.onSurface.withValues(alpha: 0.2),
                    borderRadius: AppRadius.pillRadius,
                  ),
                ),
              ),

              // Header
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(
                        alpha: isDark ? 0.18 : 0.12,
                      ),
                      borderRadius: AppRadius.mdRadius,
                      border: Border.all(
                        color: colorScheme.primary.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        'assets/svg/setting/setting_update.svg',
                        width: 24,
                        height: 24,
                        colorFilter: ColorFilter.mode(
                          colorScheme.primary,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          info != null
                              ? s.appUpdateAvailableTitle(info.latestVersion)
                              : s.appUpdateDialogTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 3),
                        if (info != null)
                          Text(
                            s.appUpdateVersionComparison(
                              info.currentVersion,
                              info.latestVersion,
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.65,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),

              if (sizeLabel != null || (info?.matchedAbi != null)) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (sizeLabel != null)
                      _buildMetaChip(context, Icons.sd_storage_rounded, sizeLabel),
                    if (info?.matchedAbi != null)
                      _buildMetaChip(
                        context,
                        Icons.memory_rounded,
                        info!.matchedAbi!,
                      ),
                  ],
                ),
              ],

              const SizedBox(height: 16),

              // Release notes (scrollable Markdown)
              Text(
                s.appUpdateReleaseNotesTitle,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: Container(
                  constraints: const BoxConstraints(minHeight: 72, maxHeight: 220),
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.onSurface.withValues(
                      alpha: isDark ? 0.05 : 0.03,
                    ),
                    borderRadius: AppRadius.mdRadius,
                    border: Border.all(
                      color: colorScheme.onSurface.withValues(alpha: 0.08),
                      width: 1,
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: (info?.releaseNotes?.trim().isNotEmpty ?? false)
                        ? MarkdownBody(
                            data: info!.releaseNotes!.trim(),
                            selectable: false,
                            styleSheet: MarkdownStyleSheet(
                              p: theme.textTheme.bodySmall?.copyWith(
                                height: 1.45,
                                color: colorScheme.onSurface,
                              ),
                              h1: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                              h2: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                              h3: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                              listBullet: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurface,
                              ),
                              code: theme.textTheme.bodySmall?.copyWith(
                                fontFamily: 'monospace',
                                color: colorScheme.primary,
                              ),
                              a: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.primary,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          )
                        : Text(
                            s.appUpdateNoReleaseNotes,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Dynamic status & action controls
              _buildStatusArea(context, state, controller, platform.supportsInAppInstall),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetaChip(BuildContext context, IconData icon, String label) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: AppRadius.pillRadius,
        border: Border.all(color: color.withValues(alpha: 0.25), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoticeBanner(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String message,
    String? title,
  }) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: AppRadius.mdRadius,
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 3),
                ],
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusArea(
    BuildContext context,
    AppUpdateState state,
    AppUpdateController controller,
    bool supportsInAppInstall,
  ) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final info = state.updateInfo;

    // Non-Android platforms open GitHub Releases externally.
    if (!supportsInAppInstall) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildNoticeBanner(
            context,
            icon: Icons.info_outline_rounded,
            color: colorScheme.primary,
            message: s.appUpdateNonAndroidNotice,
          ),
          NeumorphicButton(
            text: s.appUpdateOpenGithubButton,
            icon: Icons.open_in_new_rounded,
            onPressed: () => controller.openReleasePageInBrowser(),
          ),
        ],
      );
    }

    // No APK attached to release (e.g. legacy releases)
    if (info != null && !info.hasApkAsset) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildNoticeBanner(
            context,
            icon: Icons.warning_amber_rounded,
            color: Colors.orange,
            message: s.appUpdateNoApkAssetNotice,
          ),
          NeumorphicButton(
            text: s.appUpdateOpenGithubButton,
            icon: Icons.open_in_new_rounded,
            onPressed: () => controller.openReleasePageInBrowser(),
          ),
        ],
      );
    }

    switch (state.status) {
      case AppUpdateStatus.downloading:
        final progressText = state.totalBytes > 0
            ? '${_formatBytes(state.receivedBytes)} / ${_formatBytes(state.totalBytes)}'
            : _formatBytes(state.receivedBytes);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.appUpdateDownloadingTitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  state.totalBytes > 0 ? '${state.progressPercent}%' : '...',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            NeumorphicProgressBar(
              value: state.totalBytes > 0 ? state.progress : 0.15,
              height: 10,
            ),
            const SizedBox(height: 6),
            Text(
              progressText,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 14),
            NeumorphicButton(
              text: s.appUpdateCancelButton,
              isPrimary: false,
              icon: Icons.close_rounded,
              onPressed: () => controller.cancelDownload(),
            ),
          ],
        );

      case AppUpdateStatus.verifying:
      case AppUpdateStatus.installing:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  state.status == AppUpdateStatus.verifying
                      ? s.appUpdateVerifyingMessage
                      : s.appUpdateInstallingMessage,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );

      case AppUpdateStatus.checksumMissingWarning:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildNoticeBanner(
              context,
              icon: Icons.security_rounded,
              color: Colors.orange,
              title: s.appUpdateChecksumMissingTitle,
              message: s.appUpdateChecksumMissingMessage,
            ),
            Row(
              children: [
                Expanded(
                  child: NeumorphicButton(
                    text: s.appUpdateCancelButton,
                    isPrimary: false,
                    onPressed: () => controller.cancelDownload(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: NeumorphicButton(
                    text: s.appUpdateProceedInstallButton,
                    onPressed: () => controller.proceedWithoutChecksum(),
                  ),
                ),
              ],
            ),
          ],
        );

      case AppUpdateStatus.awaitingInstallPermission:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildNoticeBanner(
              context,
              icon: Icons.admin_panel_settings_rounded,
              color: state.permissionDeniedAfterReturn
                  ? Colors.orange
                  : colorScheme.primary,
              title: s.appUpdatePermissionTitle,
              message: state.permissionDeniedAfterReturn
                  ? s.appUpdatePermissionStillDenied
                  : s.appUpdatePermissionMessage,
            ),
            NeumorphicButton(
              text: s.appUpdateOpenSettingsButton,
              icon: Icons.settings_rounded,
              onPressed: () => controller.openInstallPermissionSettings(),
            ),
          ],
        );

      case AppUpdateStatus.readyToInstall:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NeumorphicButton(
              text: s.appUpdateInstallNowButton,
              icon: Icons.install_mobile_rounded,
              onPressed: () => controller.retryInstall(),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => controller.openReleasePageInBrowser(),
              child: Text(s.appUpdateOpenGithubButton),
            ),
          ],
        );

      case AppUpdateStatus.error:
        final failure = state.failure;
        final isSignatureIssue =
            failure?.type == AppUpdateErrorType.signatureMismatch ||
            failure?.type == AppUpdateErrorType.packageMismatch;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (failure != null)
              _buildNoticeBanner(
                context,
                icon: Icons.error_outline_rounded,
                color: colorScheme.error,
                message: _resolveFailureMessage(context, failure),
              ),
            if (isSignatureIssue)
              NeumorphicButton(
                text: s.appUpdateOpenGithubButton,
                icon: Icons.open_in_new_rounded,
                onPressed: () => controller.openReleasePageInBrowser(),
              )
            else
              NeumorphicButton(
                text: s.appUpdateRetryButton,
                icon: Icons.refresh_rounded,
                onPressed: () => controller.startDownloadAndInstall(),
              ),
          ],
        );

      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NeumorphicButton(
              text: s.appUpdateStartNowButton,
              icon: Icons.download_rounded,
              onPressed: () => controller.startDownloadAndInstall(),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => controller.openReleasePageInBrowser(),
              child: Text(s.appUpdateOpenGithubButton),
            ),
          ],
        );
    }
  }
}
