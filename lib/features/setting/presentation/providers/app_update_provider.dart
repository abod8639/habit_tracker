import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/config/app_config.dart';
import 'package:habit_tracker/core/providers/app_version_provider.dart';
import 'package:habit_tracker/core/providers/core_providers.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/setting/data/datasources/app_update_remote_datasource.dart';
import 'package:habit_tracker/features/setting/data/repositories/app_update_repository_impl.dart';
import 'package:habit_tracker/features/setting/data/services/app_update_cache_service.dart';
import 'package:habit_tracker/features/setting/data/services/app_update_downloader_service.dart';
import 'package:habit_tracker/features/setting/data/services/app_update_platform_service.dart';
import 'package:habit_tracker/features/setting/data/services/app_update_url_validator.dart';
import 'package:habit_tracker/features/setting/domain/entities/app_update_failure.dart';
import 'package:habit_tracker/features/setting/domain/entities/app_update_info.dart';
import 'package:habit_tracker/features/setting/domain/repositories/app_update_repository.dart';
import 'package:habit_tracker/features/setting/domain/usecases/check_app_update_usecase.dart';
import 'package:url_launcher/url_launcher.dart';

final appUpdateCacheServiceProvider = Provider<AppUpdateCacheService>((ref) {
  final storage = ref.watch(keyValueStorageProvider);
  return AppUpdateCacheService(storage: storage);
});

final appUpdateRemoteDataSourceProvider = Provider<AppUpdateRemoteDataSource>((
  ref,
) {
  final client = ref.watch(httpClientProvider);
  return AppUpdateRemoteDataSourceImpl(client: client);
});

final appUpdateRepositoryProvider = Provider<AppUpdateRepository>((ref) {
  final remote = ref.watch(appUpdateRemoteDataSourceProvider);
  final cache = ref.watch(appUpdateCacheServiceProvider);
  return AppUpdateRepositoryImpl(
    remoteDataSource: remote,
    cacheService: cache,
  );
});

final checkAppUpdateUseCaseProvider = Provider<CheckAppUpdateUseCase>((ref) {
  final repo = ref.watch(appUpdateRepositoryProvider);
  return CheckAppUpdateUseCase(repo);
});

final appUpdatePlatformServiceProvider = Provider<AppUpdatePlatformService>((
  ref,
) {
  return AppUpdatePlatformServiceImpl();
});

final appUpdateDownloaderServiceProvider = Provider<AppUpdateDownloaderService>(
  (ref) {
    final client = ref.watch(httpClientProvider);
    return AppUpdateDownloaderService(client: client);
  },
);

enum AppUpdateStatus {
  idle,
  checking,
  upToDate,
  updateAvailable,
  downloading,
  verifying,
  checksumMissingWarning,
  awaitingInstallPermission,
  readyToInstall,
  installing,
  error,
}

enum AppUpdateCheckOutcome {
  updateAvailable,
  upToDate,
  error,
  debounced,
  busy,
}

class AppUpdateState {
  final AppUpdateStatus status;
  final String currentVersion;
  final AppUpdateInfo? updateInfo;
  final int receivedBytes;
  final int totalBytes;
  final String? downloadedFilePath;
  final String? verifiedSha256;
  final bool permissionPromptAttempted;
  final bool permissionDeniedAfterReturn;
  final AppUpdateFailure? failure;

  const AppUpdateState({
    this.status = AppUpdateStatus.idle,
    this.currentVersion = AppConfig.appVersion,
    this.updateInfo,
    this.receivedBytes = 0,
    this.totalBytes = 0,
    this.downloadedFilePath,
    this.verifiedSha256,
    this.permissionPromptAttempted = false,
    this.permissionDeniedAfterReturn = false,
    this.failure,
  });

  double get progress {
    if (totalBytes <= 0) return 0;
    return (receivedBytes / totalBytes).clamp(0.0, 1.0);
  }

  int get progressPercent => (progress * 100).floor().clamp(0, 100);

  bool get hasActiveUpdate =>
      updateInfo != null &&
      updateInfo!.hasUpdate &&
      status != AppUpdateStatus.upToDate;

  bool get isBusy =>
      status == AppUpdateStatus.checking ||
      status == AppUpdateStatus.downloading ||
      status == AppUpdateStatus.verifying ||
      status == AppUpdateStatus.installing;

  AppUpdateState copyWith({
    AppUpdateStatus? status,
    String? currentVersion,
    AppUpdateInfo? updateInfo,
    bool clearUpdateInfo = false,
    int? receivedBytes,
    int? totalBytes,
    String? downloadedFilePath,
    bool clearDownloadedFile = false,
    String? verifiedSha256,
    bool clearVerifiedSha256 = false,
    bool? permissionPromptAttempted,
    bool? permissionDeniedAfterReturn,
    AppUpdateFailure? failure,
    bool clearFailure = false,
  }) {
    return AppUpdateState(
      status: status ?? this.status,
      currentVersion: currentVersion ?? this.currentVersion,
      updateInfo: clearUpdateInfo ? null : (updateInfo ?? this.updateInfo),
      receivedBytes: receivedBytes ?? this.receivedBytes,
      totalBytes: totalBytes ?? this.totalBytes,
      downloadedFilePath: clearDownloadedFile
          ? null
          : (downloadedFilePath ?? this.downloadedFilePath),
      verifiedSha256: clearVerifiedSha256
          ? null
          : (verifiedSha256 ?? this.verifiedSha256),
      permissionPromptAttempted:
          permissionPromptAttempted ?? this.permissionPromptAttempted,
      permissionDeniedAfterReturn:
          permissionDeniedAfterReturn ?? this.permissionDeniedAfterReturn,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }
}

/// Persistent (non-autoDispose) update controller so active downloads and progress
/// survive navigation away from SettingsPage.
final appUpdateControllerProvider =
    NotifierProvider<AppUpdateController, AppUpdateState>(
      AppUpdateController.new,
    );

class AppUpdateController extends Notifier<AppUpdateState> {
  static const Duration _manualDebounce = Duration(seconds: 10);

  UpdateDownloadCancelToken? _cancelToken;
  int _operationId = 0;
  DateTime? _lastManualCheckAt;
  bool _isHandlingResume = false;

  @override
  AppUpdateState build() {
    final version = ref.watch(appVersionProvider);
    ref.onDispose(() {
      _cancelToken?.cancel();
      _cancelToken = null;
    });
    return AppUpdateState(currentVersion: version);
  }

  /// Checks GitHub Releases for a newer version.
  /// - Silent checks obey the cache cooldown (60m) and never overwrite an active download.
  /// - Manual checks bypass the cache cooldown with a 10s debounce.
  Future<AppUpdateCheckOutcome> checkForUpdate({
    bool silent = false,
    bool forceRefresh = false,
  }) async {
    if (state.status == AppUpdateStatus.downloading ||
        state.status == AppUpdateStatus.verifying ||
        state.status == AppUpdateStatus.installing ||
        state.status == AppUpdateStatus.awaitingInstallPermission ||
        state.status == AppUpdateStatus.checking) {
      return AppUpdateCheckOutcome.busy;
    }

    if (!silent && forceRefresh) {
      final last = _lastManualCheckAt;
      if (last != null && DateTime.now().difference(last) < _manualDebounce) {
        return AppUpdateCheckOutcome.debounced;
      }
      _lastManualCheckAt = DateTime.now();
    }

    final opId = ++_operationId;
    final platform = ref.read(appUpdatePlatformServiceProvider);
    final useCase = ref.read(checkAppUpdateUseCaseProvider);
    final downloader = ref.read(appUpdateDownloaderServiceProvider);
    final currentVersion = ref.read(appVersionProvider);

    // Avoid showing disruptive loading spinner when already displaying an update silently.
    if (!silent || !state.hasActiveUpdate) {
      state = state.copyWith(
        status: AppUpdateStatus.checking,
        currentVersion: currentVersion,
        clearFailure: true,
        permissionDeniedAfterReturn: false,
      );
    }

    List<String> abis = const [];
    try {
      abis = await platform.getSupportedAbis();
    } catch (_) {
      abis = const [];
    }

    if (!ref.mounted || opId != _operationId) {
      return AppUpdateCheckOutcome.busy;
    }

    final result = await useCase(
      currentVersion: currentVersion,
      supportedAbis: abis,
      forceRefresh: forceRefresh,
    );

    if (!ref.mounted || opId != _operationId) {
      return AppUpdateCheckOutcome.busy;
    }

    return result.fold(
      (failure) {
        final typed = failure is AppUpdateFailure
            ? failure
            : AppUpdateFailure(
                type: AppUpdateErrorType.unknown,
                message: failure.message,
                cause: failure.cause,
                stackTrace: failure.stackTrace,
              );
        state = state.copyWith(
          status: AppUpdateStatus.error,
          currentVersion: currentVersion,
          failure: typed,
        );
        return AppUpdateCheckOutcome.error;
      },
      (info) {
        if (info.hasUpdate) {
          // If the same version APK is already downloaded, keep ready state.
          final keepDownloaded =
              state.updateInfo?.latestVersion == info.latestVersion &&
              state.downloadedFilePath != null &&
              state.status == AppUpdateStatus.readyToInstall;

          state = state.copyWith(
            status: keepDownloaded
                ? AppUpdateStatus.readyToInstall
                : AppUpdateStatus.updateAvailable,
            currentVersion: currentVersion,
            updateInfo: info,
            clearFailure: true,
            clearDownloadedFile: !keepDownloaded,
            clearVerifiedSha256: !keepDownloaded,
            permissionPromptAttempted: false,
            permissionDeniedAfterReturn: false,
          );
          return AppUpdateCheckOutcome.updateAvailable;
        } else {
          unawaited(downloader.cleanupOldUpdates());
          state = state.copyWith(
            status: AppUpdateStatus.upToDate,
            currentVersion: currentVersion,
            updateInfo: info,
            clearDownloadedFile: true,
            clearVerifiedSha256: true,
            clearFailure: true,
            receivedBytes: 0,
            totalBytes: 0,
            permissionPromptAttempted: false,
            permissionDeniedAfterReturn: false,
          );
          return AppUpdateCheckOutcome.upToDate;
        }
      },
    );
  }

  /// Starts streaming APK download, verifies ZIP header + SHA-256, checks install
  /// permission, and launches Android installer.
  Future<void> startDownloadAndInstall() async {
    final info = state.updateInfo;
    if (info == null || !info.hasUpdate) return;
    if (state.status == AppUpdateStatus.downloading ||
        state.status == AppUpdateStatus.verifying ||
        state.status == AppUpdateStatus.installing) {
      return;
    }

    final platform = ref.read(appUpdatePlatformServiceProvider);
    if (!platform.supportsInAppInstall || !info.hasApkAsset || info.downloadUrl.isEmpty) {
      await openReleasePageInBrowser();
      return;
    }

    final opId = ++_operationId;
    final cancelToken = UpdateDownloadCancelToken();
    _cancelToken = cancelToken;

    final downloader = ref.read(appUpdateDownloaderServiceProvider);
    final repo = ref.read(appUpdateRepositoryProvider);
    final apkName = info.apkName ?? 'habit_tracker_${info.latestVersion}.apk';

    state = state.copyWith(
      status: AppUpdateStatus.downloading,
      receivedBytes: 0,
      totalBytes: info.apkSizeBytes ?? 0,
      clearFailure: true,
      clearDownloadedFile: true,
      clearVerifiedSha256: true,
      permissionPromptAttempted: false,
      permissionDeniedAfterReturn: false,
    );

    try {
      // Resolve companion SHA-256 checksum file if inline GitHub digest was absent.
      String? expectedSha256 = info.sha256Checksum;
      if (expectedSha256 == null &&
          info.checksumFileUrl != null &&
          info.checksumFileUrl!.isNotEmpty) {
        final checksumRes = await repo.fetchExpectedSha256(
          info.checksumFileUrl!,
          apkName: apkName,
        );
        checksumRes.fold(
          (failure) {
            AppLogger.warning(
              'Could not fetch companion checksum file: ${failure.message}',
              tag: 'AppUpdateController',
            );
          },
          (parsed) => expectedSha256 = parsed,
        );
      }

      if (!ref.mounted || opId != _operationId || cancelToken.isCancelled) {
        return;
      }

      final downloaded = await downloader.downloadAndVerifyApk(
        downloadUrl: info.downloadUrl,
        apkName: apkName,
        expectedSizeBytes: info.apkSizeBytes,
        expectedSha256: expectedSha256,
        cancelToken: cancelToken,
        onProgress: (received, total) {
          if (!ref.mounted || opId != _operationId || cancelToken.isCancelled) {
            return;
          }
          state = state.copyWith(
            status: AppUpdateStatus.downloading,
            receivedBytes: received,
            totalBytes: total > 0 ? total : state.totalBytes,
          );
        },
      );

      if (!ref.mounted || opId != _operationId || cancelToken.isCancelled) {
        return;
      }

      state = state.copyWith(
        status: AppUpdateStatus.verifying,
        receivedBytes: downloaded.sizeBytes,
        totalBytes: downloaded.sizeBytes,
      );

      if (downloaded.checksumStatus == ChecksumVerificationStatus.missing) {
        state = state.copyWith(
          status: AppUpdateStatus.checksumMissingWarning,
          downloadedFilePath: downloaded.filePath,
          verifiedSha256: null,
          clearFailure: true,
        );
        return;
      }

      state = state.copyWith(
        downloadedFilePath: downloaded.filePath,
        verifiedSha256: downloaded.computedSha256,
        clearFailure: true,
      );

      await _attemptInstall(
        downloaded.filePath,
        expectedSha256: downloaded.computedSha256,
        opId: opId,
      );
    } on AppUpdateFailure catch (failure) {
      if (!ref.mounted || opId != _operationId) return;
      if (failure.type == AppUpdateErrorType.cancelled) {
        state = state.copyWith(
          status: AppUpdateStatus.updateAvailable,
          receivedBytes: 0,
          clearDownloadedFile: true,
          clearFailure: true,
        );
        return;
      }
      state = state.copyWith(
        status: AppUpdateStatus.error,
        failure: failure,
        clearDownloadedFile: true,
      );
    } catch (e, stack) {
      if (!ref.mounted || opId != _operationId) return;
      state = state.copyWith(
        status: AppUpdateStatus.error,
        failure: AppUpdateFailure(
          type: AppUpdateErrorType.unknown,
          message: e.toString(),
          cause: e,
          stackTrace: stack,
        ),
        clearDownloadedFile: true,
      );
    } finally {
      if (identical(_cancelToken, cancelToken)) {
        _cancelToken = null;
      }
    }
  }

  /// Cancels an active download and cleans up temporary `.part` files.
  Future<void> cancelDownload() async {
    final token = _cancelToken;
    _cancelToken = null;
    token?.cancel();
    _operationId++;

    final downloader = ref.read(appUpdateDownloaderServiceProvider);
    await downloader.cleanupOldUpdates(partOnly: true);

    if (!ref.mounted) return;
    if (state.hasActiveUpdate) {
      state = state.copyWith(
        status: AppUpdateStatus.updateAvailable,
        receivedBytes: 0,
        clearDownloadedFile: true,
        clearVerifiedSha256: true,
        clearFailure: true,
      );
    } else {
      state = state.copyWith(
        status: AppUpdateStatus.idle,
        receivedBytes: 0,
        clearFailure: true,
      );
    }
  }

  /// User explicitly confirmed proceeding when the release lacked a SHA-256 checksum.
  Future<void> proceedWithoutChecksum() async {
    final filePath = state.downloadedFilePath;
    if (filePath == null || filePath.isEmpty) {
      await startDownloadAndInstall();
      return;
    }
    final opId = ++_operationId;
    await _attemptInstall(filePath, expectedSha256: null, opId: opId);
  }

  /// Opens Android's "Install unknown apps" settings screen once for this session.
  Future<void> openInstallPermissionSettings() async {
    final platform = ref.read(appUpdatePlatformServiceProvider);
    state = state.copyWith(
      status: AppUpdateStatus.awaitingInstallPermission,
      permissionPromptAttempted: true,
      permissionDeniedAfterReturn: false,
      clearFailure: true,
    );
    try {
      await platform.openInstallPermissionSettings();
    } on AppUpdateFailure catch (failure) {
      if (!ref.mounted) return;
      state = state.copyWith(
        status: AppUpdateStatus.error,
        failure: failure,
      );
    }
  }

  /// Called once on `AppLifecycleState.resumed` when returning from Android settings.
  Future<void> onResumedFromPermissionSettings() async {
    if (_isHandlingResume) return;
    if (state.status != AppUpdateStatus.awaitingInstallPermission) return;

    _isHandlingResume = true;
    try {
      final platform = ref.read(appUpdatePlatformServiceProvider);
      final allowed = await platform.canRequestPackageInstalls();
      if (!ref.mounted) return;

      if (!allowed) {
        // Stay on screen with explicit retry button; never loop back into Settings.
        state = state.copyWith(
          status: AppUpdateStatus.awaitingInstallPermission,
          permissionDeniedAfterReturn: true,
        );
        return;
      }

      final filePath = state.downloadedFilePath;
      if (filePath == null || filePath.isEmpty) {
        state = state.copyWith(
          status: AppUpdateStatus.error,
          failure: const AppUpdateFailure(
            type: AppUpdateErrorType.fileNotFound,
            message: 'Cached APK file was removed by Android.',
          ),
        );
        return;
      }

      final opId = ++_operationId;
      await _attemptInstall(
        filePath,
        expectedSha256: state.verifiedSha256,
        opId: opId,
      );
    } finally {
      _isHandlingResume = false;
    }
  }

  /// Re-invokes the Android installer for an already downloaded & verified APK.
  Future<void> retryInstall() async {
    final filePath = state.downloadedFilePath;
    if (filePath == null || filePath.isEmpty) {
      await startDownloadAndInstall();
      return;
    }
    final opId = ++_operationId;
    await _attemptInstall(
      filePath,
      expectedSha256: state.verifiedSha256,
      opId: opId,
    );
  }

  Future<void> _attemptInstall(
    String filePath, {
    required String? expectedSha256,
    required int opId,
  }) async {
    final downloader = ref.read(appUpdateDownloaderServiceProvider);
    final platform = ref.read(appUpdatePlatformServiceProvider);

    // Re-verify file existence & digest (Android may purge cacheDir under pressure).
    final stillValid = await downloader.verifyExistingFile(
      filePath,
      expectedSha256: expectedSha256,
    );
    if (!ref.mounted || opId != _operationId) return;

    if (!stillValid) {
      await downloader.cleanupOldUpdates();
      state = state.copyWith(
        status: AppUpdateStatus.error,
        clearDownloadedFile: true,
        clearVerifiedSha256: true,
        failure: const AppUpdateFailure(
          type: AppUpdateErrorType.fileNotFound,
          message: 'Cached APK file is missing or corrupted. Please download again.',
        ),
      );
      return;
    }

    final allowed = await platform.canRequestPackageInstalls();
    if (!ref.mounted || opId != _operationId) return;

    if (!allowed) {
      state = state.copyWith(
        status: AppUpdateStatus.awaitingInstallPermission,
        permissionDeniedAfterReturn: state.permissionPromptAttempted,
        clearFailure: true,
      );
      return;
    }

    state = state.copyWith(
      status: AppUpdateStatus.installing,
      permissionDeniedAfterReturn: false,
      clearFailure: true,
    );

    try {
      await platform.installApk(filePath);
      if (!ref.mounted || opId != _operationId) return;
      // Keep file path ready in case user dismisses Android's installer dialog and wants to retry.
      state = state.copyWith(
        status: AppUpdateStatus.readyToInstall,
        clearFailure: true,
      );
    } on AppUpdateFailure catch (failure) {
      if (!ref.mounted || opId != _operationId) return;
      state = state.copyWith(
        status: AppUpdateStatus.error,
        failure: failure,
        clearDownloadedFile:
            failure.type == AppUpdateErrorType.fileNotFound ||
            failure.type == AppUpdateErrorType.invalidApk ||
            failure.type == AppUpdateErrorType.checksumMismatch ||
            failure.type == AppUpdateErrorType.packageMismatch,
      );
    }
  }

  Future<bool> openReleasePageInBrowser() async {
    final targetUrl = (state.updateInfo?.releaseUrl.isNotEmpty ?? false)
        ? state.updateInfo!.releaseUrl
        : AppConfig.githubReleasesUrl;
    final uri = Uri.tryParse(targetUrl);
    if (uri == null || !AppUpdateUrlValidator.isAllowedDownloadUri(uri)) {
      return false;
    }
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e, stack) {
      AppLogger.warning(
        'Could not launch release URL $targetUrl',
        tag: 'AppUpdateController',
        error: e,
        stackTrace: stack,
      );
      return false;
    }
  }
}
