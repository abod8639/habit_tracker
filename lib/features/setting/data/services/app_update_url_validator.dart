import 'package:path/path.dart' as p;

/// Pure security validation and parsing helpers for GitHub update downloads.
class AppUpdateUrlValidator {
  AppUpdateUrlValidator._();

  static final RegExp _sha256Hex = RegExp(r'^[a-fA-F0-9]{64}$');
  static final RegExp _ipv4 = RegExp(r'^\d{1,3}(\.\d{1,3}){3}$');
  static final RegExp _safeFileNameChars = RegExp(r'[^a-zA-Z0-9._-]');

  /// Allows only HTTPS URLs pointing to official GitHub release hosts on default port 443.
  static bool isAllowedDownloadUri(Uri uri) {
    if (uri.scheme.toLowerCase() != 'https') return false;
    if (uri.userInfo.isNotEmpty) return false;
    if (uri.hasPort && uri.port != 443) return false;

    final host = uri.host.trim().toLowerCase();
    if (host.isEmpty) return false;
    if (host.contains(':') || _ipv4.hasMatch(host)) return false;

    if (host == 'github.com' || host == 'api.github.com') {
      return true;
    }

    const suffix = '.githubusercontent.com';
    return host.endsWith(suffix) && host.length > suffix.length;
  }

  /// Strips directory components and unsafe characters from a remote APK asset name.
  static String sanitizeApkFileName(String rawName) {
    final base = p.basename(rawName.replaceAll('\\', '/')).trim();
    var cleaned = base.replaceAll(_safeFileNameChars, '_');
    // Remove leading dots to prevent hidden or relative traversal names like `.` or `..`
    cleaned = cleaned.replaceFirst(RegExp(r'^\.+'), '');
    if (cleaned.isEmpty) {
      cleaned = 'habit_tracker_update.apk';
    }
    if (!cleaned.toLowerCase().endsWith('.apk')) {
      cleaned = '$cleaned.apk';
    }
    if (cleaned.length > 120) {
      cleaned = '${cleaned.substring(0, 116)}.apk';
    }
    return cleaned;
  }

  /// Parses an expected SHA-256 hex digest from `.sha256` or `SHA256SUMS.txt` content.
  ///
  /// Supports:
  /// - Single digest: `<64-hex>`
  /// - Standard `sha256sum`: `<64-hex>  <filename>`
  /// - Binary `sha256sum`: `<64-hex> *<filename>`
  static String? parseSha256FromText(String content, {String? apkName}) {
    final lines = content
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty && !line.startsWith('#'))
        .toList(growable: false);

    if (lines.isEmpty) return null;

    final normalizedTarget = apkName == null
        ? null
        : p.basename(apkName.replaceAll('\\', '/')).trim().toLowerCase();

    // First pass: look for an exact filename match when apkName is provided.
    if (normalizedTarget != null && normalizedTarget.isNotEmpty) {
      for (final line in lines) {
        final match = RegExp(r'^([a-fA-F0-9]{64})\s+\*?(.+)$').firstMatch(line);
        if (match == null) continue;
        final hash = match.group(1)!.toLowerCase();
        var filePart = match.group(2)!.trim();
        if (filePart.startsWith('./')) {
          filePart = filePart.substring(2);
        }
        final base = p.basename(filePart.replaceAll('\\', '/')).toLowerCase();
        if (base == normalizedTarget) {
          return hash;
        }
      }
    }

    // Second pass: accept single raw digest only if there is a single line with just the hash.
    if (lines.length == 1) {
      final firstToken = lines.first.split(RegExp(r'\s+')).first.trim();
      if (_sha256Hex.hasMatch(firstToken)) {
        return firstToken.toLowerCase();
      }
    }

    return null;
  }
}
