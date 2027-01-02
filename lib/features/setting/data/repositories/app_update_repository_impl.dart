import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/config/app_config.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/setting/data/datasources/app_update_remote_datasource.dart';
import 'package:habit_tracker/features/setting/data/services/app_update_cache_service.dart';
import 'package:habit_tracker/features/setting/data/services/app_update_url_validator.dart';
import 'package:habit_tracker/features/setting/domain/entities/app_update_info.dart';
import 'package:habit_tracker/features/setting/domain/repositories/app_update_repository.dart';

class AppUpdateRepositoryImpl implements AppUpdateRepository {
  final AppUpdateRemoteDataSource remoteDataSource;
  final AppUpdateCacheService? cacheService;

  AppUpdateRepositoryImpl({
    required this.remoteDataSource,
    this.cacheService,
  });

  @override
  Future<Either<Failure, AppUpdateInfo>> checkForUpdate({
    String? currentVersion,
    List<String> supportedAbis = const [],
    bool forceRefresh = false,
  }) async {
    final current = (currentVersion != null && currentVersion.trim().isNotEmpty)
        ? currentVersion.trim()
        : AppConfig.appVersion;

    // Respect silent-check cooldown cache to protect unauthenticated GitHub rate limit.
    if (!forceRefresh && cacheService != null && cacheService!.isWithinCooldown()) {
      final cached = cacheService!.getCachedInfo(currentVersion: current);
      if (cached != null) {
        return Right(cached);
      }
    }

    try {
      final etag = cacheService?.getEtag();
      final result = await remoteDataSource.fetchLatestRelease(
        ifNoneMatch: etag,
      );

      // HTTP 304 does NOT count against GitHub's 60 req/hr unauthenticated limit.
      if (result.isNotModified) {
        await cacheService?.touchLastCheckTime();
        final cached = cacheService?.getCachedInfo(currentVersion: current);
        if (cached != null) {
          return Right(cached);
        }
        // Cache was cleared while ETag remained; refetch without ETag once.
        final fresh = await remoteDataSource.fetchLatestRelease(ifNoneMatch: null);
        return Right(await _mapAndCachePayload(fresh, current, supportedAbis));
      }

      return Right(await _mapAndCachePayload(result, current, supportedAbis));
    } on AppUpdateFailure catch (failure) {
      return Left(failure);
    } catch (e, stack) {
      AppLogger.warning(
        'Unexpected error checking GitHub update: $e',
        tag: 'AppUpdateRepository',
        error: e,
        stackTrace: stack,
      );
      return Left(
        AppUpdateFailure(
          type: AppUpdateErrorType.unknown,
          message: e.toString(),
          cause: e,
          stackTrace: stack,
        ),
      );
    }
  }

  Future<AppUpdateInfo> _mapAndCachePayload(
    ReleaseFetchResult result,
    String currentVersion,
    List<String> supportedAbis,
  ) async {
    final releaseData = result.payload ?? const <String, dynamic>{};

    // Never offer draft or pre-release builds through the production updater.
    final isDraft = releaseData['draft'] == true;
    final isPrerelease = releaseData['prerelease'] == true;
    if (isDraft || isPrerelease) {
      final emptyInfo = AppUpdateInfo.empty(currentVersion: currentVersion);
      await cacheService?.saveCheckResult(info: emptyInfo, etag: result.etag);
      return emptyInfo;
    }

    final rawTag = (releaseData['tag_name'] as String? ?? '').trim();
    final latest = rawTag.replaceFirst(RegExp(r'^[vV]'), '');
    final rawReleaseUrl = (releaseData['html_url'] as String? ?? '').trim();
    final releaseUri = Uri.tryParse(rawReleaseUrl);
    final releaseUrl =
        (releaseUri != null && AppUpdateUrlValidator.isAllowedDownloadUri(releaseUri))
            ? rawReleaseUrl
            : AppConfig.githubReleasesUrl;
    final releaseName = (releaseData['name'] as String?)?.trim();
    final releaseNotes = releaseData['body'] as String?;

    final rawAssets = releaseData['assets'];
    final selectedAsset = rawAssets is List
        ? AppUpdateInfo.selectBestApkAsset(
            rawAssets,
            supportedAbis: supportedAbis,
            isAllowedUri: AppUpdateUrlValidator.isAllowedDownloadUri,
          )
        : null;

    final hasUpdate = AppUpdateInfo.isRemoteNewer(currentVersion, rawTag);

    final info = AppUpdateInfo(
      hasUpdate: hasUpdate,
      currentVersion: currentVersion,
      latestVersion: latest.isNotEmpty ? latest : rawTag,
      releaseUrl: releaseUrl,
      downloadUrl: selectedAsset?.downloadUrl ?? '',
      releaseName: (releaseName != null && releaseName.isNotEmpty)
          ? releaseName
          : null,
      releaseNotes: releaseNotes,
      apkName: selectedAsset?.name,
      apkSizeBytes: selectedAsset?.sizeBytes,
      sha256Checksum: selectedAsset?.sha256Checksum,
      checksumFileUrl: selectedAsset?.checksumFileUrl,
      matchedAbi: selectedAsset?.matchedAbi,
      hasApkAsset: selectedAsset != null,
    );

    await cacheService?.saveCheckResult(info: info, etag: result.etag);
    return info;
  }

  @override
  Future<Either<Failure, String?>> fetchExpectedSha256(
    String checksumFileUrl, {
    String? apkName,
  }) async {
    try {
      final text = await remoteDataSource.fetchChecksumText(checksumFileUrl);
      final parsed = AppUpdateUrlValidator.parseSha256FromText(
        text,
        apkName: apkName,
      );
      return Right(parsed);
    } on AppUpdateFailure catch (failure) {
      return Left(failure);
    } catch (e, stack) {
      return Left(
        AppUpdateFailure(
          type: AppUpdateErrorType.unknown,
          message: e.toString(),
          cause: e,
          stackTrace: stack,
        ),
      );
    }
  }
}
