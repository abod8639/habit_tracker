import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/error/exceptions.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/home/data/datasources/habit_storage.dart';

/// Fast, in-memory cached Key-Value storage backed by SQLite (AppDatabase/AppMetadata).
/// Zero external storage dependencies and instant O(1) synchronous reads.
/// Translates low-level SQLite I/O failures to [CacheException] and handles JSON corruption gracefully.
class KeyValueStorage {
  final AppDatabase _db;
  final Map<String, String> _cache = {};
  bool _isInitialized = false;

  KeyValueStorage(this._db);

  /// Pre-loads all stored key-value pairs into memory during app bootstrap.
  /// Gracefully degrades on error by logging without throwing fatal exceptions.
  Future<void> init() async {
    if (_isInitialized) return;
    try {
      final records =
          await (_db.select(_db.appMetadata)..where(
                (t) =>
                    t.key.like('${HabitStorage.habitStrengthPrefix}%').not() &
                    t.key.like('HABIT_STRENGTH_%').not() &
                    t.key.like('vault_data_%').not() &
                    t.key.equals('ai_chat_history').not(),
              ))
              .get();
      for (final r in records) {
        _cache[r.key] = r.value;
      }
      _isInitialized = true;
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to pre-fill KeyValueStorage cache from DB',
        tag: 'KeyValueStorage',
        error: e,
        stackTrace: stack,
      );
    }
  }

  /// Synchronous instant lookup for string values.
  String? getString(String key, {String? defaultValue}) {
    return _cache[key] ?? defaultValue;
  }

  /// Sets a string value with immediate in-memory update and asynchronous SQLite persistence.
  /// If database insertion fails, in-memory cache is reverted and [CacheException] is thrown.
  Future<void> setString(String key, String value) async {
    final previousValue = _cache[key];
    _cache[key] = value;
    try {
      await _db
          .into(_db.appMetadata)
          .insertOnConflictUpdate(
            AppMetadataCompanion(
              key: Value(key),
              value: Value(value),
            ),
          );
    } catch (e, stack) {
      // Revert in-memory cache on write failure to guarantee consistency
      if (previousValue != null) {
        _cache[key] = previousValue;
      } else {
        _cache.remove(key);
      }
      AppLogger.error(
        'Failed to persist string key: $key to storage',
        tag: 'KeyValueStorage',
        error: e,
        stackTrace: stack,
      );
      Error.throwWithStackTrace(
        CacheException('Failed to persist key "$key"', cause: e, stackTrace: stack),
        stack,
      );
    }
  }

  /// Synchronous instant lookup for boolean values.
  bool getBool(String key, {bool defaultValue = false}) {
    final val = _cache[key];
    if (val == null) return defaultValue;
    return val == 'true' || val == '1';
  }

  /// Sets a boolean value.
  Future<void> setBool(String key, bool value) async {
    await setString(key, value.toString());
  }

  /// Synchronous instant lookup for integer values.
  int? getInt(String key, {int? defaultValue}) {
    final val = _cache[key];
    if (val == null) return defaultValue;
    return int.tryParse(val) ?? defaultValue;
  }

  /// Sets an integer value.
  Future<void> setInt(String key, int value) async {
    await setString(key, value.toString());
  }

  /// Synchronous instant lookup for JSON objects.
  /// Gracefully catches corrupted JSON payloads and returns `null`.
  Map<String, dynamic>? getJson(String key) {
    final val = _cache[key];
    if (val == null) return null;
    try {
      final decoded = jsonDecode(val);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to decode JSON map for key: $key',
        tag: 'KeyValueStorage',
        error: e,
        stackTrace: stack,
      );
    }
    return null;
  }

  /// Synchronous instant lookup for JSON lists.
  /// Gracefully catches corrupted JSON payloads and returns `null`.
  List<dynamic>? getJsonList(String key) {
    final val = _cache[key];
    if (val == null) return null;
    try {
      final decoded = jsonDecode(val);
      if (decoded is List) return decoded;
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to decode JSON list for key: $key',
        tag: 'KeyValueStorage',
        error: e,
        stackTrace: stack,
      );
    }
    return null;
  }

  /// Sets any JSON serializable object.
  /// Throws [ParsingException] if the object cannot be serialized to JSON.
  Future<void> setJson(String key, dynamic value) async {
    try {
      final jsonStr = jsonEncode(value);
      await setString(key, jsonStr);
    } on JsonUnsupportedObjectError catch (e, stack) {
      AppLogger.error(
        'Unsupported JSON object for key: $key',
        tag: 'KeyValueStorage',
        error: e,
        stackTrace: stack,
      );
      Error.throwWithStackTrace(
        ParsingException('Failed to encode JSON for key: $key', e, stack),
        stack,
      );
    }
  }

  /// Removes a key from both memory and SQLite storage.
  /// Reverts in-memory cache and throws [CacheException] if DB deletion fails.
  Future<void> remove(String key) async {
    final previousValue = _cache[key];
    _cache.remove(key);
    try {
      await (_db.delete(_db.appMetadata)..where((t) => t.key.equals(key))).go();
    } catch (e, stack) {
      if (previousValue != null) {
        _cache[key] = previousValue;
      }
      AppLogger.error(
        'Failed to delete key: $key from storage',
        tag: 'KeyValueStorage',
        error: e,
        stackTrace: stack,
      );
      Error.throwWithStackTrace(
        CacheException('Failed to delete key: $key', cause: e, stackTrace: stack),
        stack,
      );
    }
  }

  /// Direct on-demand lookup for large metadata strings (e.g. AI chat history)
  /// without polluting the in-memory cache.
  Future<String?> getRawMetadata(String key) async {
    try {
      final record = await (_db.select(
        _db.appMetadata,
      )..where((t) => t.key.equals(key))).getSingleOrNull();
      return record?.value;
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to query raw metadata for key: $key',
        tag: 'KeyValueStorage',
        error: e,
        stackTrace: stack,
      );
      return null;
    }
  }

  /// Sets raw metadata directly in SQLite without keeping it in RAM cache.
  Future<void> setRawMetadata(String key, String value) async {
    try {
      await _db
          .into(_db.appMetadata)
          .insertOnConflictUpdate(
            AppMetadataCompanion(
              key: Value(key),
              value: Value(value),
            ),
          );
    } catch (e, stack) {
      AppLogger.error(
        'Failed to set raw metadata for key: $key',
        tag: 'KeyValueStorage',
        error: e,
        stackTrace: stack,
      );
      Error.throwWithStackTrace(
        CacheException('Failed to set raw metadata for key: $key', cause: e, stackTrace: stack),
        stack,
      );
    }
  }

  /// Clears all application preference keys from memory and SQLite storage,
  /// preserving historical habit strengths and vault backups.
  Future<void> clear() async {
    _cache.clear();
    try {
      await (_db.delete(_db.appMetadata)..where(
            (t) =>
                t.key.like('${HabitStorage.habitStrengthPrefix}%').not() &
                t.key.like('HABIT_STRENGTH_%').not() &
                t.key.like('vault_data_%').not(),
          ))
          .go();
    } catch (e, stack) {
      AppLogger.error(
        'Failed to clear KeyValueStorage metadata from DB',
        tag: 'KeyValueStorage',
        error: e,
        stackTrace: stack,
      );
      Error.throwWithStackTrace(
        CacheException('Failed to clear storage metadata', cause: e, stackTrace: stack),
        stack,
      );
    }
  }
}
