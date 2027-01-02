import 'dart:async';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/setting/data/services/app_update_url_validator.dart';
import 'package:habit_tracker/features/setting/domain/entities/app_update_failure.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class UpdateDownloadCancelToken {
  bool _isCancelled = false;
  final List<void Function()> _listeners = [];

  bool get isCancelled => _isCancelled;

  void cancel() {
    if (_isCancelled) return;
    _isCancelled = true;
    for (final listener in List<void Function()>.from(_listeners)) {
      listener();
    }
    _listeners.clear();
  }

  void addListener(void Function() listener) {
    if (_isCancelled) {
      listener();
    } else {
      _listeners.add(listener);
    }
  }
}

enum ChecksumVerificationStatus {
  verified,
  missing,
  mismatch,
}

class DownloadedApkResult {
  final String filePath;
  final int sizeBytes;
  final String computedSha256;
  final ChecksumVerificationStatus checksumStatus;

  const DownloadedApkResult({
    required this.filePath,
    required this.sizeBytes,
    required this.computedSha256,
    required this.checksumStatus,
  });
}

class AppUpdateDownloaderService {
  static const int maxApkBytes = 250 * 1024 * 1024; // 250 MB safety cap
  static const int maxRedirects = 5;
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration idleChunkTimeout = Duration(seconds: 30);
  static const Duration progressThrottle = Duration(milliseconds: 100);
  static const String updatesFolderName = 'updates';

  static const List<int> _zipMagicBytes = [0x50, 0x4B, 0x03, 0x04];

  final http.Client client;
  final Future<Directory> Function() _cacheDirProvider;

  AppUpdateDownloaderService({
    required this.client,
    Future<Directory> Function()? cacheDirProvider,
  }) : _cacheDirProvider = cacheDirProvider ?? getTemporaryDirectory;

  Future<Directory> _getUpdatesDir() async {
    final cacheDir = await _cacheDirProvider();
    final updatesDir = Directory(p.join(cacheDir.path, updatesFolderName));
    if (!await updatesDir.exists()) {
      await updatesDir.create(recursive: true);
    }
    return updatesDir;
  }

  /// Removes stale APKs and `.part` temp files from `<cacheDir>/updates/`.
  Future<void> cleanupOldUpdates({bool partOnly = false}) async {
    try {
      final cacheDir = await _cacheDirProvider();
      final updatesDir = Directory(p.join(cacheDir.path, updatesFolderName));
      if (!await updatesDir.exists()) return;

      await for (final entity in updatesDir.list(followLinks: false)) {
        if (entity is! File) continue;
        final lower = entity.path.toLowerCase();
        if (partOnly && !lower.endsWith('.part')) continue;
        try {
          await entity.delete();
        } catch (_) {
          // Best-effort cleanup
        }
      }
    } catch (e) {
      AppLogger.warning(
        'Failed to clean up old update files: $e',
        tag: 'AppUpdateDownloaderService',
      );
    }
  }

  /// Streams an APK over validated HTTPS GitHub redirects, verifies ZIP header,
  /// exact size, and optional SHA-256 digest before returning the final file path.
  Future<DownloadedApkResult> downloadAndVerifyApk({
    required String downloadUrl,
    required String apkName,
    int? expectedSizeBytes,
    String? expectedSha256,
    required void Function(int receivedBytes, int totalBytes) onProgress,
    UpdateDownloadCancelToken? cancelToken,
  }) async {
    final initialUri = Uri.tryParse(downloadUrl);
    if (initialUri == null || !AppUpdateUrlValidator.isAllowedDownloadUri(initialUri)) {
      throw const AppUpdateFailure(
        type: AppUpdateErrorType.invalidUrl,
        message: 'Download URL is not an allowed GitHub HTTPS origin.',
      );
    }

    if (expectedSizeBytes != null && expectedSizeBytes > maxApkBytes) {
      throw const AppUpdateFailure(
        type: AppUpdateErrorType.invalidApk,
        message: 'Update package exceeds maximum allowed size.',
      );
    }

    final updatesDir = await _getUpdatesDir();
    final safeName = AppUpdateUrlValidator.sanitizeApkFileName(apkName);
    final finalFile = File(p.join(updatesDir.path, safeName));
    final partFile = File(p.join(updatesDir.path, '$safeName.part'));

    // Clear previous incomplete downloads and stale target
    await cleanupOldUpdates(partOnly: true);
    if (await finalFile.exists()) {
      await _safeDelete(finalFile);
    }

    http.StreamedResponse? response;
    IOSink? sink;

    try {
      response = await _sendWithSafeRedirects(initialUri, cancelToken: cancelToken);

      final contentLength = response.contentLength;
      final totalBytes = (contentLength != null && contentLength > 0)
          ? contentLength
          : (expectedSizeBytes != null && expectedSizeBytes > 0 ? expectedSizeBytes : 0);

      if (totalBytes > maxApkBytes) {
        throw const AppUpdateFailure(
          type: AppUpdateErrorType.invalidApk,
          message: 'Remote APK size exceeds maximum allowed limit (250 MB).',
        );
      }

      sink = partFile.openWrite(mode: FileMode.writeOnly);
      var receivedBytes = 0;
      var lastReportedPercent = -1;
      var lastReportedAt = DateTime.fromMillisecondsSinceEpoch(0);
      final headerBytes = <int>[];

      final iterator = StreamIterator<List<int>>(response.stream);
      try {
        while (true) {
          if (cancelToken?.isCancelled ?? false) {
            throw const AppUpdateFailure(
              type: AppUpdateErrorType.cancelled,
              message: 'Download cancelled.',
            );
          }

          final hasNext = await iterator.moveNext().timeout(
            idleChunkTimeout,
            onTimeout: () {
              throw const AppUpdateFailure(
                type: AppUpdateErrorType.timeout,
                message: 'Download stalled due to network timeout.',
              );
            },
          );

          if (!hasNext) break;

          if (cancelToken?.isCancelled ?? false) {
            throw const AppUpdateFailure(
              type: AppUpdateErrorType.cancelled,
              message: 'Download cancelled.',
            );
          }

          final chunk = iterator.current;
          if (chunk.isEmpty) continue;

          receivedBytes += chunk.length;
          if (receivedBytes > maxApkBytes) {
            throw const AppUpdateFailure(
              type: AppUpdateErrorType.invalidApk,
              message: 'Downloaded stream exceeded maximum allowed size.',
            );
          }

          if (headerBytes.length < _zipMagicBytes.length) {
            final needed = _zipMagicBytes.length - headerBytes.length;
            headerBytes.addAll(chunk.take(needed));
          }

          sink.add(chunk);

          final now = DateTime.now();
          final percent = totalBytes > 0
              ? ((receivedBytes / totalBytes) * 100).floor().clamp(0, 100)
              : -1;
          final shouldEmit =
              now.difference(lastReportedAt) >= progressThrottle ||
              (percent >= 0 && percent != lastReportedPercent);
          if (shouldEmit) {
            lastReportedAt = now;
            lastReportedPercent = percent;
            onProgress(receivedBytes, totalBytes);
          }
        }
      } finally {
        await iterator.cancel();
      }

      await sink.flush();
      await sink.close();
      sink = null;

      if (receivedBytes <= 0) {
        throw const AppUpdateFailure(
          type: AppUpdateErrorType.invalidApk,
          message: 'Downloaded APK file is empty.',
        );
      }

      if (contentLength != null && contentLength > 0 && receivedBytes != contentLength) {
        throw const AppUpdateFailure(
          type: AppUpdateErrorType.network,
          message: 'Download was incomplete. Please try again.',
        );
      }

      if (!_hasZipMagicBytes(headerBytes)) {
        throw const AppUpdateFailure(
          type: AppUpdateErrorType.invalidApk,
          message: 'Downloaded file is not a valid APK archive.',
        );
      }

      onProgress(receivedBytes, totalBytes > 0 ? totalBytes : receivedBytes);

      final normalizedExpected = expectedSha256?.trim().toLowerCase();
      final computedDigest = await sha256.bind(partFile.openRead()).first;
      final computedHex = computedDigest.toString().toLowerCase();

      final ChecksumVerificationStatus checksumStatus;
      if (normalizedExpected != null && normalizedExpected.isNotEmpty) {
        if (computedHex != normalizedExpected) {
          throw const AppUpdateFailure(
            type: AppUpdateErrorType.checksumMismatch,
            message: 'SHA-256 verification failed. The downloaded file was deleted.',
          );
        }
        checksumStatus = ChecksumVerificationStatus.verified;
      } else {
        checksumStatus = ChecksumVerificationStatus.missing;
      }

      final movedFile = await partFile.rename(finalFile.path);
      return DownloadedApkResult(
        filePath: movedFile.path,
        sizeBytes: receivedBytes,
        computedSha256: computedHex,
        checksumStatus: checksumStatus,
      );
    } on AppUpdateFailure {
      await _closeSinkQuietly(sink);
      await _safeDelete(partFile);
      rethrow;
    } on FileSystemException catch (e, stack) {
      await _closeSinkQuietly(sink);
      await _safeDelete(partFile);
      final isDiskFull =
          e.osError?.errorCode == 28 ||
          e.message.toLowerCase().contains('no space') ||
          e.message.toLowerCase().contains('disk full');
      throw AppUpdateFailure(
        type: isDiskFull ? AppUpdateErrorType.diskSpace : AppUpdateErrorType.installFailed,
        message: isDiskFull
            ? 'Not enough storage space to download the update.'
            : 'Storage error while saving update file.',
        cause: e,
        stackTrace: stack,
      );
    } on SocketException catch (e, stack) {
      await _closeSinkQuietly(sink);
      await _safeDelete(partFile);
      throw AppUpdateFailure(
        type: AppUpdateErrorType.network,
        message: 'Network error while downloading update.',
        cause: e,
        stackTrace: stack,
      );
    } on TimeoutException catch (e, stack) {
      await _closeSinkQuietly(sink);
      await _safeDelete(partFile);
      throw AppUpdateFailure(
        type: AppUpdateErrorType.timeout,
        message: 'Connection timed out while downloading update.',
        cause: e,
        stackTrace: stack,
      );
    } catch (e, stack) {
      await _closeSinkQuietly(sink);
      await _safeDelete(partFile);
      if (cancelToken?.isCancelled ?? false) {
        throw const AppUpdateFailure(
          type: AppUpdateErrorType.cancelled,
          message: 'Download cancelled.',
        );
      }
      throw AppUpdateFailure(
        type: AppUpdateErrorType.unknown,
        message: e.toString(),
        cause: e,
        stackTrace: stack,
      );
    }
  }

  /// Re-checks that a previously downloaded file still exists (cacheDir may be purged by OS)
  /// and still matches its expected SHA-256 digest before invoking the installer.
  Future<bool> verifyExistingFile(String filePath, {String? expectedSha256}) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return false;
      final length = await file.length();
      if (length <= 4 || length > maxApkBytes) return false;

      final header = <int>[];
      await for (final chunk in file.openRead(0, 4)) {
        header.addAll(chunk);
      }
      if (!_hasZipMagicBytes(header)) return false;

      final normalizedExpected = expectedSha256?.trim().toLowerCase();
      if (normalizedExpected != null && normalizedExpected.isNotEmpty) {
        final computed = (await sha256.bind(file.openRead()).first)
            .toString()
            .toLowerCase();
        return computed == normalizedExpected;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<http.StreamedResponse> _sendWithSafeRedirects(
    Uri initialUri, {
    UpdateDownloadCancelToken? cancelToken,
  }) async {
    var currentUri = initialUri;

    for (var hop = 0; hop <= maxRedirects; hop++) {
      if (cancelToken?.isCancelled ?? false) {
        throw const AppUpdateFailure(
          type: AppUpdateErrorType.cancelled,
          message: 'Download cancelled.',
        );
      }

      if (!AppUpdateUrlValidator.isAllowedDownloadUri(currentUri)) {
        throw const AppUpdateFailure(
          type: AppUpdateErrorType.invalidUrl,
          message: 'Blocked redirect to untrusted host.',
        );
      }

      final request = http.Request('GET', currentUri)
        ..followRedirects = false
        ..headers['User-Agent'] = 'HabitTracker-App'
        ..headers['Accept'] = 'application/octet-stream';

      final streamed = await client.send(request).timeout(
        connectTimeout,
        onTimeout: () {
          throw const AppUpdateFailure(
            type: AppUpdateErrorType.timeout,
            message: 'Timed out connecting to GitHub download server.',
          );
        },
      );

      final code = streamed.statusCode;
      if (code >= 300 && code < 400) {
        final location = streamed.headers['location'];
        // Drain redirect body so the socket can be reused/closed cleanly
        unawaited(streamed.stream.drain<void>());
        if (location == null || location.trim().isEmpty) {
          throw const AppUpdateFailure(
            type: AppUpdateErrorType.server,
            message: 'Invalid redirect response from download server.',
          );
        }
        currentUri = currentUri.resolve(location.trim());
        continue;
      }

      if (code == 200) {
        return streamed;
      }

      unawaited(streamed.stream.drain<void>());
      if (code == 403 || code == 429) {
        throw const AppUpdateFailure(
          type: AppUpdateErrorType.rateLimited,
          message: 'GitHub download rate limit reached. Please try again later.',
        );
      }
      throw AppUpdateFailure(
        type: AppUpdateErrorType.server,
        message: 'Download failed with HTTP status $code.',
      );
    }

    throw const AppUpdateFailure(
      type: AppUpdateErrorType.invalidUrl,
      message: 'Too many redirects while downloading update.',
    );
  }

  static bool _hasZipMagicBytes(List<int> header) {
    if (header.length < _zipMagicBytes.length) return false;
    for (var i = 0; i < _zipMagicBytes.length; i++) {
      if (header[i] != _zipMagicBytes[i]) return false;
    }
    return true;
  }

  static Future<void> _closeSinkQuietly(IOSink? sink) async {
    if (sink == null) return;
    try {
      await sink.close();
    } catch (_) {
      // Ignore close failures during cleanup
    }
  }

  static Future<void> _safeDelete(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best-effort cleanup
    }
  }
}
