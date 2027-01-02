import 'dart:convert';
import 'package:habit_tracker/core/storage/key_value_storage.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/setting/domain/entities/app_update_info.dart';

/// Persists compact GitHub release metadata and ETag in SQLite-backed [KeyValueStorage].
/// Only a tiny summary is stored to avoid inflating the in-memory metadata cache.
class AppUpdateCacheService {
  static const String _etagKey = 'app_update_etag';
  static const String _lastCheckMsKey = 'app_update_last_check_ms';
  static const String _cachedInfoKey = 'app_update_cached_info_json';

  static const Duration defaultSilentCooldown = Duration(minutes: 60);

  final KeyValueStorage _storage;
  final DateTime Function() _now;

  AppUpdateCacheService({
    required KeyValueStorage storage,
    DateTime Function()? now,
  }) : _storage = storage,
       _now = now ?? DateTime.now;

  String? getEtag() {
    final value = _storage.getString(_etagKey);
    return (value != null && value.trim().isNotEmpty) ? value.trim() : null;
  }

  DateTime? getLastCheckTime() {
    final ms = _storage.getInt(_lastCheckMsKey);
    if (ms == null || ms <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  bool isWithinCooldown({Duration cooldown = defaultSilentCooldown}) {
    final lastCheck = getLastCheckTime();
    if (lastCheck == null) return false;
    final elapsed = _now().difference(lastCheck);
    return !elapsed.isNegative && elapsed < cooldown;
  }

  AppUpdateInfo? getCachedInfo({required String currentVersion}) {
    final raw = _storage.getString(_cachedInfoKey);
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = json.decode(raw);
      if (decoded is Map) {
        return AppUpdateInfo.fromCacheMap(
          Map<String, dynamic>.from(decoded),
          currentVersion: currentVersion,
        );
      }
    } catch (e) {
      AppLogger.warning(
        'Ignoring corrupted cached update metadata: $e',
        tag: 'AppUpdateCacheService',
      );
    }
    return null;
  }

  Future<void> saveCheckResult({
    required AppUpdateInfo info,
    String? etag,
  }) async {
    try {
      await _storage.setInt(_lastCheckMsKey, _now().millisecondsSinceEpoch);
      await _storage.setString(_cachedInfoKey, json.encode(info.toCacheMap()));
      if (etag != null && etag.trim().isNotEmpty) {
        await _storage.setString(_etagKey, etag.trim());
      }
    } catch (e) {
      AppLogger.warning(
        'Failed to cache app update metadata: $e',
        tag: 'AppUpdateCacheService',
      );
    }
  }

  Future<void> touchLastCheckTime() async {
    try {
      await _storage.setInt(_lastCheckMsKey, _now().millisecondsSinceEpoch);
    } catch (e) {
      AppLogger.warning(
        'Failed to update last check timestamp: $e',
        tag: 'AppUpdateCacheService',
      );
    }
  }
}
