import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/storage/key_value_storage.dart';
import 'package:habit_tracker/core/providers/app_version_provider.dart';
import 'package:habit_tracker/features/setting/data/datasources/app_update_remote_datasource.dart';
import 'package:habit_tracker/features/setting/data/repositories/app_update_repository_impl.dart';
import 'package:habit_tracker/features/setting/data/services/app_update_cache_service.dart';
import 'package:habit_tracker/features/setting/data/services/app_update_downloader_service.dart';
import 'package:habit_tracker/features/setting/data/services/app_update_platform_service.dart';
import 'package:habit_tracker/features/setting/data/services/app_update_url_validator.dart';
import 'package:habit_tracker/features/setting/domain/entities/app_update_failure.dart';
import 'package:habit_tracker/features/setting/domain/entities/app_update_info.dart';
import 'package:habit_tracker/features/setting/domain/usecases/check_app_update_usecase.dart';
import 'package:habit_tracker/features/setting/presentation/providers/app_update_provider.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class MockAppUpdateRemoteDataSource implements AppUpdateRemoteDataSource {
  ReleaseFetchResult? mockResult;
  String? mockChecksumText;
  Object? exceptionToThrow;
  String? lastIfNoneMatch;
  int fetchCalls = 0;

  MockAppUpdateRemoteDataSource({
    this.mockResult,
    this.mockChecksumText,
    this.exceptionToThrow,
  });

  @override
  Future<ReleaseFetchResult> fetchLatestRelease({String? ifNoneMatch}) async {
    fetchCalls++;
    lastIfNoneMatch = ifNoneMatch;
    if (exceptionToThrow != null) {
      throw exceptionToThrow!;
    }
    return mockResult ?? const ReleaseFetchResult(statusCode: 200, payload: {});
  }

  @override
  Future<String> fetchChecksumText(String url) async {
    if (exceptionToThrow != null) {
      throw exceptionToThrow!;
    }
    return mockChecksumText ?? '';
  }
}

class FakeAppUpdatePlatformService implements AppUpdatePlatformService {
  @override
  bool supportsInAppInstall;
  List<String> abis;
  bool canInstall;
  int openSettingsCalls = 0;
  int installCalls = 0;
  Object? installException;

  FakeAppUpdatePlatformService({
    this.supportsInAppInstall = true,
    this.abis = const ['arm64-v8a', 'armeabi-v7a'],
    this.canInstall = true,
  });

  @override
  Future<List<String>> getSupportedAbis() async => abis;

  @override
  Future<bool> canRequestPackageInstalls() async => canInstall;

  @override
  Future<void> openInstallPermissionSettings() async {
    openSettingsCalls++;
  }

  @override
  Future<void> installApk(String filePath) async {
    installCalls++;
    if (installException != null) {
      throw installException!;
    }
  }
}

class InMemoryUpdateCacheService extends AppUpdateCacheService {
  String? _etag;
  DateTime? _lastCheck;
  AppUpdateInfo? _cached;
  final DateTime Function() _clock;

  InMemoryUpdateCacheService({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(storage: _DummyStorage(), now: clock);

  @override
  String? getEtag() => _etag;

  @override
  DateTime? getLastCheckTime() => _lastCheck;

  @override
  bool isWithinCooldown({Duration cooldown = AppUpdateCacheService.defaultSilentCooldown}) {
    final last = _lastCheck;
    if (last == null) return false;
    final elapsed = _clock().difference(last);
    return !elapsed.isNegative && elapsed < cooldown;
  }

  @override
  AppUpdateInfo? getCachedInfo({required String currentVersion}) {
    final c = _cached;
    if (c == null) return null;
    return c.copyWith(
      currentVersion: currentVersion,
      hasUpdate: AppUpdateInfo.isRemoteNewer(currentVersion, c.latestVersion),
    );
  }

  @override
  Future<void> saveCheckResult({required AppUpdateInfo info, String? etag}) async {
    _lastCheck = _clock();
    _cached = info;
    if (etag != null && etag.isNotEmpty) {
      _etag = etag;
    }
  }

  @override
  Future<void> touchLastCheckTime() async {
    _lastCheck = _clock();
  }
}

// Minimal stub so InMemoryUpdateCacheService never touches SQLite.
class _DummyStorage implements KeyValueStorage {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Uint8List _makeFakeZipBytes([String payload = 'habit_tracker_apk_payload']) {
  return Uint8List.fromList([
    0x50,
    0x4B,
    0x03,
    0x04,
    ...utf8.encode(payload),
  ]);
}

void main() {
  group('AppUpdateInfo.isRemoteNewer', () {
    test('returns true when remote version is greater', () {
      expect(AppUpdateInfo.isRemoteNewer('1.4.0', '1.5.0'), isTrue);
      expect(AppUpdateInfo.isRemoteNewer('1.4.0', 'V1.5.0'), isTrue);
      expect(AppUpdateInfo.isRemoteNewer('1.4.0', 'v1.5'), isTrue);
      expect(AppUpdateInfo.isRemoteNewer('1.4.0', '1.4.1'), isTrue);
      expect(AppUpdateInfo.isRemoteNewer('1.4.0', '2.0.0'), isTrue);
      expect(AppUpdateInfo.isRemoteNewer('1.4.0', 'V1.4.1-alpha'), isTrue);
    });

    test('returns false when equal or older', () {
      expect(AppUpdateInfo.isRemoteNewer('1.4.0', '1.4.0'), isFalse);
      expect(AppUpdateInfo.isRemoteNewer('1.4.0', 'V1.4.0'), isFalse);
      expect(AppUpdateInfo.isRemoteNewer('1.4.0', 'v1.4'), isFalse);
      expect(AppUpdateInfo.isRemoteNewer('1.4.0', '1.3.9'), isFalse);
      expect(AppUpdateInfo.isRemoteNewer('2.0.0', '1.9.9'), isFalse);
      expect(AppUpdateInfo.isRemoteNewer('1.4.0', 'V1.4.0-beta'), isFalse);
    });

    test('rejects malformed version strings safely', () {
      expect(AppUpdateInfo.isRemoteNewer('1.4.0', ''), isFalse);
      expect(AppUpdateInfo.isRemoteNewer('1.4.0', 'latest'), isFalse);
      expect(AppUpdateInfo.isRemoteNewer('1.4.0', 'release-abc'), isFalse);
      expect(AppUpdateInfo.isRemoteNewer('invalid', '1.5.0'), isFalse);
      expect(AppUpdateInfo.isRemoteNewer('1.4.0', '1.2.3.4'), isFalse);
    });
  });

  group('AppUpdateInfo.selectBestApkAsset', () {
    final validDigest =
        'sha256:0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef';
    final splitAssets = [
      {
        'name': 'app-armeabi-v7a-release.apk',
        'size': 20000000,
        'browser_download_url':
            'https://github.com/abod8639/habit_tracker/releases/download/V1.5.0/app-armeabi-v7a-release.apk',
      },
      {
        'name': 'app-arm64-v8a-release.apk',
        'size': 22000000,
        'digest': validDigest,
        'browser_download_url':
            'https://github.com/abod8639/habit_tracker/releases/download/V1.5.0/app-arm64-v8a-release.apk',
      },
      {
        'name': 'app-x86_64-release.apk',
        'size': 24000000,
        'browser_download_url':
            'https://github.com/abod8639/habit_tracker/releases/download/V1.5.0/app-x86_64-release.apk',
      },
      {
        'name': 'SHA256SUMS.txt',
        'browser_download_url':
            'https://github.com/abod8639/habit_tracker/releases/download/V1.5.0/SHA256SUMS.txt',
      },
    ];

    test('picks highest-priority matching ABI and inline SHA-256 digest', () {
      final selected = AppUpdateInfo.selectBestApkAsset(
        splitAssets,
        supportedAbis: const ['arm64-v8a', 'armeabi-v7a'],
        isAllowedUri: AppUpdateUrlValidator.isAllowedDownloadUri,
      );

      expect(selected, isNotNull);
      expect(selected!.name, 'app-arm64-v8a-release.apk');
      expect(selected.matchedAbi, 'arm64-v8a');
      expect(selected.sizeBytes, 22000000);
      expect(
        selected.sha256Checksum,
        '0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef',
      );
      expect(selected.checksumFileUrl, isNull);
    });

    test('falls back to SHA256SUMS.txt when inline digest is missing', () {
      final selected = AppUpdateInfo.selectBestApkAsset(
        splitAssets,
        supportedAbis: const ['x86_64'],
        isAllowedUri: AppUpdateUrlValidator.isAllowedDownloadUri,
      );

      expect(selected, isNotNull);
      expect(selected!.name, 'app-x86_64-release.apk');
      expect(selected.sha256Checksum, isNull);
      expect(selected.checksumFileUrl, endsWith('SHA256SUMS.txt'));
    });

    test('rejects untrusted HTTP/non-GitHub asset URLs', () {
      final badAssets = [
        {
          'name': 'app-arm64-v8a-release.apk',
          'browser_download_url': 'http://github.com/a/b/c.apk',
        },
        {
          'name': 'app-arm64-v8a-release.apk',
          'browser_download_url': 'https://evil.example.com/app.apk',
        },
      ];
      final selected = AppUpdateInfo.selectBestApkAsset(
        badAssets,
        supportedAbis: const ['arm64-v8a'],
        isAllowedUri: AppUpdateUrlValidator.isAllowedDownloadUri,
      );
      expect(selected, isNull);
    });
  });

  group('AppUpdateUrlValidator', () {
    test('validates GitHub HTTPS allowlist strictly', () {
      expect(
        AppUpdateUrlValidator.isAllowedDownloadUri(
          Uri.parse('https://github.com/abod8639/habit_tracker/releases'),
        ),
        isTrue,
      );
      expect(
        AppUpdateUrlValidator.isAllowedDownloadUri(
          Uri.parse('https://objects.githubusercontent.com/some/asset'),
        ),
        isTrue,
      );
      expect(
        AppUpdateUrlValidator.isAllowedDownloadUri(
          Uri.parse('https://release-assets.githubusercontent.com/asset'),
        ),
        isTrue,
      );
      expect(
        AppUpdateUrlValidator.isAllowedDownloadUri(
          Uri.parse('http://github.com/abod8639/habit_tracker'),
        ),
        isFalse,
      );
      expect(
        AppUpdateUrlValidator.isAllowedDownloadUri(
          Uri.parse('https://github.com.evil.com/app.apk'),
        ),
        isFalse,
      );
      expect(
        AppUpdateUrlValidator.isAllowedDownloadUri(
          Uri.parse('https://user:pass@github.com/a/b.apk'),
        ),
        isFalse,
      );
      expect(
        AppUpdateUrlValidator.isAllowedDownloadUri(
          Uri.parse('https://github.com:8443/a/b.apk'),
        ),
        isFalse,
      );
      expect(
        AppUpdateUrlValidator.isAllowedDownloadUri(
          Uri.parse('https://127.0.0.1/app.apk'),
        ),
        isFalse,
      );
    });

    test('sanitizes traversal and unsafe characters in APK filenames', () {
      expect(
        AppUpdateUrlValidator.sanitizeApkFileName('../../evil/app.apk'),
        'app.apk',
      );
      expect(
        AppUpdateUrlValidator.sanitizeApkFileName(r'..\bad name$.apk'),
        'bad_name_.apk',
      );
      expect(
        AppUpdateUrlValidator.sanitizeApkFileName('..'),
        'habit_tracker_update.apk',
      );
    });

    test('parses SHA256SUMS.txt including binary * prefix', () {
      const h1 =
          'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
      const h2 =
          'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb';
      final content = '$h1  app-armeabi-v7a-release.apk\n$h2 *./app-arm64-v8a-release.apk\n';

      expect(
        AppUpdateUrlValidator.parseSha256FromText(
          content,
          apkName: 'app-arm64-v8a-release.apk',
        ),
        h2,
      );
      expect(
        AppUpdateUrlValidator.parseSha256FromText(content, apkName: 'missing.apk'),
        isNull,
      );
      expect(AppUpdateUrlValidator.parseSha256FromText(h1), h1);
    });
  });

  group('AppUpdateRemoteDataSourceImpl', () {
    test('handles 304 Not Modified with ETag header', () async {
      String? sentIfNoneMatch;
      final client = MockClient((request) async {
        sentIfNoneMatch = request.headers['if-none-match'];
        return http.Response('', 304, headers: {'etag': '"abc"'});
      });

      final ds = AppUpdateRemoteDataSourceImpl(client: client);
      final res = await ds.fetchLatestRelease(ifNoneMatch: '"abc"');

      expect(sentIfNoneMatch, '"abc"');
      expect(res.isNotModified, isTrue);
      expect(res.statusCode, 304);
      expect(res.etag, '"abc"');
    });

    test('maps 403 rate limit to AppUpdateFailure.rateLimited (not Gemini)', () async {
      final resetEpoch =
          (DateTime.now().add(const Duration(minutes: 20)).millisecondsSinceEpoch ~/ 1000)
              .toString();
      final client = MockClient((_) async {
        return http.Response(
          'rate limited',
          403,
          headers: {
            'x-ratelimit-remaining': '0',
            'x-ratelimit-reset': resetEpoch,
          },
        );
      });

      final ds = AppUpdateRemoteDataSourceImpl(client: client);
      await expectLater(
        () => ds.fetchLatestRelease(),
        throwsA(
          isA<AppUpdateFailure>()
              .having((f) => f.type, 'type', AppUpdateErrorType.rateLimited)
              .having((f) => f.retryAfter, 'retryAfter', isNotNull)
              .having(
                (f) => f.message.toLowerCase().contains('ai model'),
                'no Gemini leakage',
                isFalse,
              ),
        ),
      );
    });

    test('maps 404 to AppUpdateErrorType.noReleases', () async {
      final client = MockClient((_) async => http.Response('not found', 404));
      final ds = AppUpdateRemoteDataSourceImpl(client: client);
      await expectLater(
        () => ds.fetchLatestRelease(),
        throwsA(
          isA<AppUpdateFailure>().having(
            (f) => f.type,
            'type',
            AppUpdateErrorType.noReleases,
          ),
        ),
      );
    });
  });

  group('AppUpdateRepositoryImpl', () {
    test('skips draft and prerelease releases', () async {
      final mockDs = MockAppUpdateRemoteDataSource(
        mockResult: const ReleaseFetchResult(
          statusCode: 200,
          payload: {
            'tag_name': 'V2.0.0',
            'prerelease': true,
            'assets': [],
          },
        ),
      );
      final repo = AppUpdateRepositoryImpl(remoteDataSource: mockDs);
      final result = await repo.checkForUpdate(currentVersion: '1.4.0');

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (info) => expect(info.hasUpdate, isFalse),
      );
    });

    test('sets hasApkAsset = false when release has no assets (no broken fallback)', () async {
      final mockDs = MockAppUpdateRemoteDataSource(
        mockResult: const ReleaseFetchResult(
          statusCode: 200,
          payload: {
            'tag_name': 'V1.5.0',
            'html_url': 'https://github.com/abod8639/habit_tracker/releases/tag/V1.5.0',
            'assets': [],
          },
        ),
      );
      final repo = AppUpdateRepositoryImpl(remoteDataSource: mockDs);
      final result = await repo.checkForUpdate(currentVersion: '1.4.0');

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (info) {
          expect(info.hasUpdate, isTrue);
          expect(info.hasApkAsset, isFalse);
          expect(info.downloadUrl, isEmpty);
        },
      );
    });

    test('uses cache cooldown on silent check and bypasses when forceRefresh = true', () async {
      var now = DateTime(2027, 1, 2, 10, 0);
      final cache = InMemoryUpdateCacheService(clock: () => now);
      final mockDs = MockAppUpdateRemoteDataSource(
        mockResult: const ReleaseFetchResult(
          statusCode: 200,
          etag: '"etag-1"',
          payload: {
            'tag_name': 'V1.5.0',
            'html_url': 'https://github.com/abod8639/habit_tracker/releases/tag/V1.5.0',
            'assets': [],
          },
        ),
      );
      final repo = AppUpdateRepositoryImpl(
        remoteDataSource: mockDs,
        cacheService: cache,
      );

      await repo.checkForUpdate(currentVersion: '1.4.0', forceRefresh: false);
      expect(mockDs.fetchCalls, 1);

      now = now.add(const Duration(minutes: 15));
      await repo.checkForUpdate(currentVersion: '1.4.0', forceRefresh: false);
      expect(mockDs.fetchCalls, 1);

      await repo.checkForUpdate(currentVersion: '1.4.0', forceRefresh: true);
      expect(mockDs.fetchCalls, 2);
      expect(mockDs.lastIfNoneMatch, '"etag-1"');
    });
  });

  group('AppUpdateDownloaderService', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('habit_update_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('follows safe redirect, checks ZIP header, and verifies SHA-256', () async {
      final bytes = _makeFakeZipBytes();
      final expectedHash = sha256.convert(bytes).toString();

      final client = MockClient.streaming((request, _) async {
        if (request.url.host == 'github.com') {
          return http.StreamedResponse(
            const Stream<List<int>>.empty(),
            302,
            headers: {
              'location':
                  'https://objects.githubusercontent.com/releases/app-arm64-v8a-release.apk',
            },
          );
        }
        return http.StreamedResponse(
          Stream.value(bytes),
          200,
          contentLength: bytes.length,
        );
      });

      final downloader = AppUpdateDownloaderService(
        client: client,
        cacheDirProvider: () async => tempDir,
      );

      final progressEvents = <int>[];
      final result = await downloader.downloadAndVerifyApk(
        downloadUrl:
            'https://github.com/abod8639/habit_tracker/releases/download/V1.5.0/app-arm64-v8a-release.apk',
        apkName: 'app-arm64-v8a-release.apk',
        expectedSizeBytes: bytes.length,
        expectedSha256: expectedHash,
        onProgress: (received, total) => progressEvents.add(received),
      );

      expect(result.checksumStatus, ChecksumVerificationStatus.verified);
      expect(result.computedSha256, expectedHash);
      expect(await File(result.filePath).exists(), isTrue);
      expect(progressEvents, isNotEmpty);
    });

    test('blocks redirect to untrusted external host', () async {
      final client = MockClient.streaming((request, _) async {
        return http.StreamedResponse(
          const Stream<List<int>>.empty(),
          302,
          headers: {'location': 'https://evil.example.com/payload.apk'},
        );
      });

      final downloader = AppUpdateDownloaderService(
        client: client,
        cacheDirProvider: () async => tempDir,
      );

      await expectLater(
        () => downloader.downloadAndVerifyApk(
          downloadUrl:
              'https://github.com/abod8639/habit_tracker/releases/download/V1.5.0/app.apk',
          apkName: 'app.apk',
          onProgress: (_, _) {},
        ),
        throwsA(
          isA<AppUpdateFailure>().having(
            (f) => f.type,
            'type',
            AppUpdateErrorType.invalidUrl,
          ),
        ),
      );
    });

    test('rejects non-ZIP HTML payload and deletes partial file', () async {
      final htmlBytes = utf8.encode('<html>Not an APK</html>');
      final client = MockClient.streaming((request, _) async {
        return http.StreamedResponse(
          Stream.value(htmlBytes),
          200,
          contentLength: htmlBytes.length,
        );
      });

      final downloader = AppUpdateDownloaderService(
        client: client,
        cacheDirProvider: () async => tempDir,
      );

      await expectLater(
        () => downloader.downloadAndVerifyApk(
          downloadUrl:
              'https://github.com/abod8639/habit_tracker/releases/download/V1.5.0/app.apk',
          apkName: 'app.apk',
          onProgress: (_, _) {},
        ),
        throwsA(
          isA<AppUpdateFailure>().having(
            (f) => f.type,
            'type',
            AppUpdateErrorType.invalidApk,
          ),
        ),
      );

      final updatesDir = Directory('${tempDir.path}/updates');
      expect(await updatesDir.list().isEmpty, isTrue);
    });

    test('deletes file immediately on SHA-256 mismatch', () async {
      final bytes = _makeFakeZipBytes();
      final client = MockClient.streaming((request, _) async {
        return http.StreamedResponse(
          Stream.value(bytes),
          200,
          contentLength: bytes.length,
        );
      });

      final downloader = AppUpdateDownloaderService(
        client: client,
        cacheDirProvider: () async => tempDir,
      );

      await expectLater(
        () => downloader.downloadAndVerifyApk(
          downloadUrl:
              'https://github.com/abod8639/habit_tracker/releases/download/V1.5.0/app.apk',
          apkName: 'app.apk',
          expectedSha256: '0' * 64,
          onProgress: (_, _) {},
        ),
        throwsA(
          isA<AppUpdateFailure>().having(
            (f) => f.type,
            'type',
            AppUpdateErrorType.checksumMismatch,
          ),
        ),
      );

      final updatesDir = Directory('${tempDir.path}/updates');
      expect(await updatesDir.list().isEmpty, isTrue);
    });

    test('reports ChecksumVerificationStatus.missing when digest absent', () async {
      final bytes = _makeFakeZipBytes();
      final client = MockClient.streaming((request, _) async {
        return http.StreamedResponse(
          Stream.value(bytes),
          200,
          contentLength: bytes.length,
        );
      });

      final downloader = AppUpdateDownloaderService(
        client: client,
        cacheDirProvider: () async => tempDir,
      );

      final result = await downloader.downloadAndVerifyApk(
        downloadUrl:
            'https://github.com/abod8639/habit_tracker/releases/download/V1.5.0/app.apk',
        apkName: 'app.apk',
        onProgress: (_, _) {},
      );

      expect(result.checksumStatus, ChecksumVerificationStatus.missing);
      expect(await File(result.filePath).exists(), isTrue);
    });
  });

  group('AppUpdateController', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('habit_ctrl_test_');
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('transitions through checksumMissingWarning and permission resume without loop', () async {
      final bytes = _makeFakeZipBytes();
      final mockDs = MockAppUpdateRemoteDataSource(
        mockResult: ReleaseFetchResult(
          statusCode: 200,
          payload: {
            'tag_name': 'V1.5.0',
            'html_url': 'https://github.com/abod8639/habit_tracker/releases/tag/V1.5.0',
            'assets': [
              {
                'name': 'app-arm64-v8a-release.apk',
                'size': bytes.length,
                'browser_download_url':
                    'https://github.com/abod8639/habit_tracker/releases/download/V1.5.0/app-arm64-v8a-release.apk',
              },
            ],
          },
        ),
      );

      final fakePlatform = FakeAppUpdatePlatformService(canInstall: false);
      final client = MockClient.streaming((request, _) async {
        return http.StreamedResponse(
          Stream.value(bytes),
          200,
          contentLength: bytes.length,
        );
      });

      final repo = AppUpdateRepositoryImpl(remoteDataSource: mockDs);
      final container = ProviderContainer(
        overrides: [
          appVersionProvider.overrideWithValue('1.4.0'),
          appUpdateRepositoryProvider.overrideWithValue(repo),
          checkAppUpdateUseCaseProvider.overrideWithValue(CheckAppUpdateUseCase(repo)),
          appUpdatePlatformServiceProvider.overrideWithValue(fakePlatform),
          appUpdateDownloaderServiceProvider.overrideWithValue(
            AppUpdateDownloaderService(
              client: client,
              cacheDirProvider: () async => tempDir,
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final controller = container.read(appUpdateControllerProvider.notifier);

      final outcome = await controller.checkForUpdate(forceRefresh: true);
      expect(outcome, AppUpdateCheckOutcome.updateAvailable);
      expect(
        container.read(appUpdateControllerProvider).status,
        AppUpdateStatus.updateAvailable,
      );

      await controller.startDownloadAndInstall();
      expect(
        container.read(appUpdateControllerProvider).status,
        AppUpdateStatus.checksumMissingWarning,
      );

      await controller.proceedWithoutChecksum();
      expect(
        container.read(appUpdateControllerProvider).status,
        AppUpdateStatus.awaitingInstallPermission,
      );

      await controller.openInstallPermissionSettings();
      expect(fakePlatform.openSettingsCalls, 1);

      // Returning with permission still denied must NOT reopen Settings in a loop.
      await controller.onResumedFromPermissionSettings();
      expect(
        container.read(appUpdateControllerProvider).status,
        AppUpdateStatus.awaitingInstallPermission,
      );
      expect(
        container.read(appUpdateControllerProvider).permissionDeniedAfterReturn,
        isTrue,
      );
      expect(fakePlatform.openSettingsCalls, 1);

      // Granting permission resumes and launches the installer cleanly.
      fakePlatform.canInstall = true;
      await controller.onResumedFromPermissionSettings();
      expect(fakePlatform.installCalls, 1);
      expect(
        container.read(appUpdateControllerProvider).status,
        AppUpdateStatus.readyToInstall,
      );
    });
  });
}
