import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:habit_tracker/core/config/app_config.dart';
import 'package:habit_tracker/features/setting/data/services/app_update_url_validator.dart';
import 'package:habit_tracker/features/setting/domain/entities/app_update_failure.dart';
import 'package:http/http.dart' as http;

class ReleaseFetchResult {
  final int statusCode;
  final Map<String, dynamic>? payload;
  final String? etag;
  final bool isNotModified;

  const ReleaseFetchResult({
    required this.statusCode,
    this.payload,
    this.etag,
    this.isNotModified = false,
  });
}

abstract class AppUpdateRemoteDataSource {
  Future<ReleaseFetchResult> fetchLatestRelease({String? ifNoneMatch});
  Future<String> fetchChecksumText(String url);
}

class AppUpdateRemoteDataSourceImpl implements AppUpdateRemoteDataSource {
  final http.Client client;

  AppUpdateRemoteDataSourceImpl({http.Client? client})
    : client = client ?? http.Client();

  static const Duration _requestTimeout = Duration(seconds: 10);
  static const Duration _isolateTimeout = Duration(seconds: 5);
  static const int _maxChecksumBytes = 64 * 1024; // 64 KB cap
  static const int _maxRedirects = 5;

  @override
  Future<ReleaseFetchResult> fetchLatestRelease({String? ifNoneMatch}) async {
    final uri = Uri.parse(
      'https://api.github.com/repos/${AppConfig.githubOwner}/${AppConfig.githubRepo}/releases/latest',
    );

    final headers = <String, String>{
      'Accept': 'application/vnd.github+json',
      'X-GitHub-Api-Version': '2022-11-28',
      'User-Agent': 'HabitTracker-App',
    };
    if (ifNoneMatch != null && ifNoneMatch.trim().isNotEmpty) {
      headers['If-None-Match'] = ifNoneMatch.trim();
    }

    try {
      final response = await client
          .get(uri, headers: headers)
          .timeout(
            _requestTimeout,
            onTimeout: () {
              throw const AppUpdateFailure(
                type: AppUpdateErrorType.timeout,
                message: 'GitHub update check timed out.',
              );
            },
          );

      final etag = response.headers['etag'];

      if (response.statusCode == 304) {
        return ReleaseFetchResult(
          statusCode: 304,
          etag: etag ?? ifNoneMatch,
          isNotModified: true,
        );
      }

      if (response.statusCode == 200) {
        final payload = await compute(
          _isolateParseReleasePayload,
          response.body,
        ).timeout(
          _isolateTimeout,
          onTimeout: () {
            throw const AppUpdateFailure(
              type: AppUpdateErrorType.timeout,
              message: 'Parsing release payload timed out.',
            );
          },
        );
        return ReleaseFetchResult(
          statusCode: 200,
          payload: payload,
          etag: etag,
        );
      }

      if (response.statusCode == 404) {
        throw const AppUpdateFailure(
          type: AppUpdateErrorType.noReleases,
          message: 'No published releases found on GitHub.',
        );
      }

      final remaining = response.headers['x-ratelimit-remaining'];
      if (response.statusCode == 429 ||
          (response.statusCode == 403 && remaining == '0')) {
        throw AppUpdateFailure(
          type: AppUpdateErrorType.rateLimited,
          message: 'GitHub API rate limit reached. Please try again later.',
          retryAfter: _parseRateLimitReset(response.headers['x-ratelimit-reset']),
        );
      }

      throw AppUpdateFailure(
        type: AppUpdateErrorType.server,
        message: 'GitHub API responded with status ${response.statusCode}.',
      );
    } on AppUpdateFailure {
      rethrow;
    } on SocketException catch (e, stack) {
      throw AppUpdateFailure(
        type: AppUpdateErrorType.network,
        message: 'No internet connection.',
        cause: e,
        stackTrace: stack,
      );
    } on TimeoutException catch (e, stack) {
      throw AppUpdateFailure(
        type: AppUpdateErrorType.timeout,
        message: 'GitHub update check timed out.',
        cause: e,
        stackTrace: stack,
      );
    } catch (e, stack) {
      throw AppUpdateFailure(
        type: AppUpdateErrorType.network,
        message: e.toString(),
        cause: e,
        stackTrace: stack,
      );
    }
  }

  @override
  Future<String> fetchChecksumText(String url) async {
    final initialUri = Uri.tryParse(url);
    if (initialUri == null || !AppUpdateUrlValidator.isAllowedDownloadUri(initialUri)) {
      throw const AppUpdateFailure(
        type: AppUpdateErrorType.invalidUrl,
        message: 'Checksum URL is not an allowed GitHub HTTPS origin.',
      );
    }
    var currentUri = initialUri;

    try {
      for (var hop = 0; hop <= _maxRedirects; hop++) {
        if (!AppUpdateUrlValidator.isAllowedDownloadUri(currentUri)) {
          throw const AppUpdateFailure(
            type: AppUpdateErrorType.invalidUrl,
            message: 'Blocked redirect to untrusted checksum host.',
          );
        }

        final request = http.Request('GET', currentUri)
          ..followRedirects = false
          ..headers['User-Agent'] = 'HabitTracker-App';

        final streamed = await client.send(request).timeout(
          _requestTimeout,
          onTimeout: () {
            throw const AppUpdateFailure(
              type: AppUpdateErrorType.timeout,
              message: 'Fetching checksum timed out.',
            );
          },
        );

        final code = streamed.statusCode;
        if (code >= 300 && code < 400) {
          final location = streamed.headers['location'];
          unawaited(streamed.stream.drain<void>());
          if (location == null || location.trim().isEmpty) {
            throw const AppUpdateFailure(
              type: AppUpdateErrorType.server,
              message: 'Invalid redirect while fetching checksum.',
            );
          }
          currentUri = currentUri.resolve(location.trim());
          continue;
        }

        if (code != 200) {
          unawaited(streamed.stream.drain<void>());
          throw AppUpdateFailure(
            type: AppUpdateErrorType.server,
            message: 'Checksum download returned status $code.',
          );
        }

        final contentLength = streamed.contentLength;
        if (contentLength != null && contentLength > _maxChecksumBytes) {
          unawaited(streamed.stream.drain<void>());
          throw const AppUpdateFailure(
            type: AppUpdateErrorType.parsing,
            message: 'Checksum file exceeds allowed size limit.',
          );
        }

        final buffer = <int>[];
        await for (final chunk in streamed.stream.timeout(_requestTimeout)) {
          buffer.addAll(chunk);
          if (buffer.length > _maxChecksumBytes) {
            throw const AppUpdateFailure(
              type: AppUpdateErrorType.parsing,
              message: 'Checksum file exceeds allowed size limit.',
            );
          }
        }
        return utf8.decode(buffer, allowMalformed: true);
      }

      throw const AppUpdateFailure(
        type: AppUpdateErrorType.invalidUrl,
        message: 'Too many redirects while fetching checksum.',
      );
    } on AppUpdateFailure {
      rethrow;
    } on SocketException catch (e, stack) {
      throw AppUpdateFailure(
        type: AppUpdateErrorType.network,
        message: 'No internet connection while fetching checksum.',
        cause: e,
        stackTrace: stack,
      );
    } on TimeoutException catch (e, stack) {
      throw AppUpdateFailure(
        type: AppUpdateErrorType.timeout,
        message: 'Checksum request timed out.',
        cause: e,
        stackTrace: stack,
      );
    }
  }

  static DateTime? _parseRateLimitReset(String? rawHeader) {
    if (rawHeader == null) return null;
    final epochSeconds = int.tryParse(rawHeader.trim());
    if (epochSeconds == null || epochSeconds <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(epochSeconds * 1000);
  }

  static Map<String, dynamic> _isolateParseReleasePayload(String responseBody) {
    try {
      final decoded = json.decode(responseBody);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
      throw const AppUpdateFailure(
        type: AppUpdateErrorType.parsing,
        message: 'Unexpected release JSON format.',
      );
    } on FormatException catch (e) {
      throw AppUpdateFailure(
        type: AppUpdateErrorType.parsing,
        message: 'Corrupted GitHub response JSON: ${e.message}',
        cause: e,
      );
    }
  }
}
