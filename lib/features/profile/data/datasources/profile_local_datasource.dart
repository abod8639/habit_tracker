import 'dart:convert';
import 'package:habit_tracker/core/storage/key_value_storage.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import '../models/user_profile_model.dart';

abstract class ProfileLocalDataSource {
  ProfileBundleModel? getCachedProfileBundle();
  Future<void> cacheProfileBundle(ProfileBundleModel bundle);
  Future<void> clearCachedProfile();
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  static const String _cacheKey = 'cached_profile_bundle_v1';
  final KeyValueStorage storage;

  ProfileLocalDataSourceImpl({required this.storage});

  @override
  ProfileBundleModel? getCachedProfileBundle() {
    try {
      final raw = storage.getString(_cacheKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return ProfileBundleModel.fromMap(decoded);
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to decode cached profile bundle',
        tag: 'ProfileLocalDataSource',
        error: e,
        stackTrace: stack,
      );
      return null;
    }
  }

  @override
  Future<void> cacheProfileBundle(ProfileBundleModel bundle) async {
    try {
      await storage.setString(_cacheKey, jsonEncode(bundle.toMap()));
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to cache profile bundle locally',
        tag: 'ProfileLocalDataSource',
        error: e,
        stackTrace: stack,
      );
    }
  }

  @override
  Future<void> clearCachedProfile() async {
    await storage.remove(_cacheKey);
  }
}
