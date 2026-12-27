import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Centralized application configuration with fail-fast validation.
class AppConfig {
  AppConfig._();

  /// Current installed application version
  static const String appVersion = '1.4.0';

  /// GitHub repository information
  static const String githubOwner = 'abod8639';
  static const String githubRepo = 'habit_tracker';

  /// GitHub repository URL
  static const String githubRepoUrl =
      'https://github.com/$githubOwner/$githubRepo';

  /// Direct fallback APK download URL (GitHub Releases latest asset)
  static const String fallbackApkUrl =
      'https://github.com/$githubOwner/$githubRepo/releases/latest/download/app-release.apk';

  /// Web release page URL
  static const String githubReleasesUrl =
      'https://github.com/$githubOwner/$githubRepo/releases';

  /// Validates core application configuration invariants.
  /// Throws [StateError] or [FormatException] if any required invariant is violated.
  static void validate() {
    if (appVersion.trim().isEmpty) {
      throw StateError('AppConfig: appVersion cannot be empty.');
    }
    final versionRegex = RegExp(r'^\d+\.\d+\.\d+');
    if (!versionRegex.hasMatch(appVersion)) {
      throw FormatException('AppConfig: appVersion "$appVersion" is not valid semver.');
    }

    final fallbackUri = Uri.tryParse(fallbackApkUrl);
    if (fallbackUri == null || !fallbackUri.hasScheme || !fallbackUri.hasAuthority) {
      throw FormatException('AppConfig: fallbackApkUrl "$fallbackApkUrl" is an invalid URL.');
    }

    final releasesUri = Uri.tryParse(githubReleasesUrl);
    if (releasesUri == null || !releasesUri.hasScheme || !releasesUri.hasAuthority) {
      throw FormatException('AppConfig: githubReleasesUrl "$githubReleasesUrl" is an invalid URL.');
    }
  }

  /// Retrieves a required configuration string from dotenv or throws [StateError].
  static String getRequiredEnv(String key) {
    if (!dotenv.isInitialized) {
      throw StateError('AppConfig: dotenv is not initialized when reading "$key".');
    }
    final value = dotenv.env[key];
    if (value == null || value.trim().isEmpty) {
      throw StateError('AppConfig: Missing required environment variable "$key".');
    }
    return value.trim();
  }

  /// Retrieves an optional configuration string from dotenv, returning [fallback] if absent.
  static String getOptionalEnv(String key, [String fallback = '']) {
    if (!dotenv.isInitialized) return fallback;
    final value = dotenv.env[key];
    return (value != null && value.trim().isNotEmpty) ? value.trim() : fallback;
  }
}

/// Riverpod provider exposing the validated [AppConfig].
final appConfigProvider = Provider<AppConfig>((ref) {
  AppConfig.validate();
  return AppConfig._();
});
