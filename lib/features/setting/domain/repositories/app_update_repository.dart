import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/features/setting/domain/entities/app_update_info.dart';

abstract class AppUpdateRepository {
  /// Checks GitHub for the latest non-draft, non-prerelease release and compares
  /// with the installed version.
  ///
  /// When [forceRefresh] is `false`, respects the silent-check cooldown cache.
  /// Returns `null` inside `Right(null)` when silent check was skipped by cooldown
  /// with no cached release info.
  Future<Either<Failure, AppUpdateInfo>> checkForUpdate({
    String? currentVersion,
    List<String> supportedAbis = const [],
    bool forceRefresh = false,
  });

  /// Fetches and parses the expected SHA-256 hex digest from a companion `.sha256`
  /// or `SHA256SUMS.txt` asset URL.
  Future<Either<Failure, String?>> fetchExpectedSha256(
    String checksumFileUrl, {
    String? apkName,
  });
}
