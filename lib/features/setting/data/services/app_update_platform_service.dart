import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/setting/domain/entities/app_update_failure.dart';

/// Abstraction for native Android update capabilities (ABI detection, install permission, APK install).
/// Swap implementations behind this interface if migrating from `ACTION_VIEW` to `PackageInstaller`.
abstract class AppUpdatePlatformService {
  bool get supportsInAppInstall;
  Future<List<String>> getSupportedAbis();
  Future<bool> canRequestPackageInstalls();
  Future<void> openInstallPermissionSettings();
  Future<void> installApk(String filePath);
}

class AppUpdatePlatformServiceImpl implements AppUpdatePlatformService {
  static const MethodChannel _channel = MethodChannel(
    'com.example.habit_tracker/app_update',
  );

  @override
  bool get supportsInAppInstall =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<List<String>> getSupportedAbis() async {
    if (!supportsInAppInstall) return const [];
    try {
      final result = await _channel.invokeListMethod<String>('getSupportedAbis');
      return result ?? const [];
    } catch (e) {
      AppLogger.warning(
        'Could not query supported ABIs: $e',
        tag: 'AppUpdatePlatformService',
      );
      return const [];
    }
  }

  @override
  Future<bool> canRequestPackageInstalls() async {
    if (!supportsInAppInstall) return false;
    try {
      final allowed = await _channel.invokeMethod<bool>(
        'canRequestPackageInstalls',
      );
      return allowed ?? false;
    } catch (e) {
      AppLogger.warning(
        'Could not check install permission: $e',
        tag: 'AppUpdatePlatformService',
      );
      return false;
    }
  }

  @override
  Future<void> openInstallPermissionSettings() async {
    if (!supportsInAppInstall) return;
    try {
      await _channel.invokeMethod<bool>('openInstallPermissionSettings');
    } on PlatformException catch (e, stack) {
      throw AppUpdateFailure(
        type: AppUpdateErrorType.installFailed,
        message: e.message ?? 'Could not open install permission settings.',
        cause: e,
        stackTrace: stack,
      );
    }
  }

  @override
  Future<void> installApk(String filePath) async {
    if (!supportsInAppInstall) {
      throw const AppUpdateFailure(
        type: AppUpdateErrorType.installFailed,
        message: 'Direct APK installation is only supported on Android.',
      );
    }

    try {
      await _channel.invokeMethod<bool>('installApk', {
        'filePath': filePath,
      });
    } on PlatformException catch (e, stack) {
      final type = switch (e.code) {
        'INVALID_APK' => AppUpdateErrorType.invalidApk,
        'PACKAGE_MISMATCH' => AppUpdateErrorType.packageMismatch,
        'SIGNATURE_MISMATCH' => AppUpdateErrorType.signatureMismatch,
        'FILE_NOT_FOUND' => AppUpdateErrorType.fileNotFound,
        _ => AppUpdateErrorType.installFailed,
      };
      throw AppUpdateFailure(
        type: type,
        message: e.message ?? 'Failed to launch Android package installer.',
        cause: e,
        stackTrace: stack,
      );
    } catch (e, stack) {
      throw AppUpdateFailure(
        type: AppUpdateErrorType.installFailed,
        message: e.toString(),
        cause: e,
        stackTrace: stack,
      );
    }
  }
}
