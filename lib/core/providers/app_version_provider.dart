import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/config/app_config.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Loads platform package metadata once, falling back cleanly in tests or unsupported environments.
final packageInfoProvider = FutureProvider<PackageInfo?>((ref) async {
  try {
    return await PackageInfo.fromPlatform();
  } catch (e, stack) {
    AppLogger.warning(
      'Failed to read PackageInfo; falling back to AppConfig.appVersion',
      tag: 'AppVersionProvider',
      error: e,
      stackTrace: stack,
    );
    return null;
  }
});

/// Single source of truth for the installed application semantic version (e.g. `1.4.0`).
final appVersionProvider = Provider<String>((ref) {
  final info = ref.watch(packageInfoProvider).asData?.value;
  final version = info?.version.trim();
  if (version != null && version.isNotEmpty) {
    return version;
  }
  return AppConfig.appVersion;
});

/// Installed platform build number / versionCode (e.g. `1`).
final appBuildNumberProvider = Provider<String>((ref) {
  final info = ref.watch(packageInfoProvider).asData?.value;
  final build = info?.buildNumber.trim();
  if (build != null && build.isNotEmpty) {
    return build;
  }
  return '0';
});
