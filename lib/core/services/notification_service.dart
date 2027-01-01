import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as fln;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../routes/app_router.dart';
import '../routes/app_routes.dart';
import '../utils/app_logger.dart';

class NotificationService {
  static NotificationService? _instance;

  factory NotificationService() {
    _instance ??= NotificationService._internal();
    return _instance!;
  }

  NotificationService._internal();

  @visibleForTesting
  NotificationService.forTesting();

  static const int testNotificationId = 777;
  static const int dailyReminderId = 1001;
  static const int streakStage1Id = 2001; // 9:00 PM
  static const int streakStage2Id = 2002; // 10:00 PM

  static const String streakFlameSvgAsset = 'assets/svg/badges/streak_flame.svg';
  static const String streakUrgentSvgAsset = 'assets/svg/lightning.svg';
  static const String dailyTargetSvgAsset = 'assets/svg/target.svg';

  static const MethodChannel _defaultBatteryChannel = MethodChannel(
    'com.example.habit_tracker/battery_optimization',
  );

  MethodChannel batteryChannel = _defaultBatteryChannel;

  final fln.FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      fln.FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  String? _pendingNavigationPayload;
  final Map<String, String> _cachedIconPaths = {};

  Future<void> init() async {
    if (_isInitialized) return;

    tz.initializeTimeZones();
    try {
      final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
      final identifier = timeZoneInfo.identifier;
      tz.setLocalLocation(tz.getLocation(identifier));
      AppLogger.debug('NotificationService: Timezone initialized to $identifier', tag: 'NotificationService');
    } catch (e, stack) {
      AppLogger.warning('NotificationService: Error getting timezone: $e', tag: 'NotificationService', error: e, stackTrace: stack);
      try {
        tz.setLocalLocation(tz.getLocation('UTC'));
      } catch (err, errStack) {
        AppLogger.error('Failed to set UTC timezone fallback', tag: 'NotificationService', error: err, stackTrace: errStack);
      }
    }

    const fln.AndroidInitializationSettings initializationSettingsAndroid =
        fln.AndroidInitializationSettings('@mipmap/ic_launcher');

    const fln.DarwinInitializationSettings initializationSettingsDarwin =
        fln.DarwinInitializationSettings(
          requestSoundPermission: true,
          requestBadgePermission: true,
          requestAlertPermission: true,
        );

    const fln.LinuxInitializationSettings initializationSettingsLinux =
        fln.LinuxInitializationSettings(
          defaultActionName: 'Open notification',
        );

    final fln.InitializationSettings initializationSettings =
        fln.InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsDarwin,
          macOS: initializationSettingsDarwin,
          linux: initializationSettingsLinux,
        );

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (fln.NotificationResponse response) {
        AppLogger.debug(
          'Notification clicked with payload: ${response.payload}',
          tag: 'NotificationService',
        );
        handleNotificationPayload(response.payload);
      },
    );

    try {
      final launchDetails =
          await flutterLocalNotificationsPlugin.getNotificationAppLaunchDetails();
      if (launchDetails != null &&
          launchDetails.didNotificationLaunchApp &&
          launchDetails.notificationResponse?.payload != null) {
        _pendingNavigationPayload = launchDetails.notificationResponse!.payload;
      }
    } catch (e, stack) {
      AppLogger.warning(
        'NotificationService: Failed to inspect launch details: $e',
        tag: 'NotificationService',
        error: e,
        stackTrace: stack,
      );
    }

    await _precacheNotificationIcons();

    // Create Notification Channels explicitly on Android
    final androidPlugin = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          fln.AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(
        const fln.AndroidNotificationChannel(
          'daily_reminder_channel',
          'Daily Reminders',
          description: 'Daily reminders for your habits',
          importance: fln.Importance.max,
          enableVibration: true,
          playSound: true,
        ),
      );

      await androidPlugin.createNotificationChannel(
        const fln.AndroidNotificationChannel(
          'immediate_channel',
          'Immediate Notifications',
          description: 'Notifications that show immediately',
          importance: fln.Importance.max,
          enableVibration: true,
          playSound: true,
        ),
      );

      await androidPlugin.createNotificationChannel(
        const fln.AndroidNotificationChannel(
          'fcm_channel',
          'Firebase Notifications',
          description: 'Notifications received from Firebase Cloud Messaging',
          importance: fln.Importance.max,
          enableVibration: true,
          playSound: true,
        ),
      );

      await androidPlugin.createNotificationChannel(
        const fln.AndroidNotificationChannel(
          'social_channel',
          'Social & Challenges',
          description:
              'Notifications for friend requests and 1v1 duel updates',
          importance: fln.Importance.max,
          enableVibration: true,
          playSound: true,
        ),
      );
    }

    _isInitialized = true;
  }

  /// Checks if the application is exempted from battery optimizations on Android.
  Future<bool> isIgnoringBatteryOptimizations() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }
    try {
      final result = await batteryChannel.invokeMethod<bool>(
        'isIgnoringBatteryOptimizations',
      );
      return result ?? true;
    } catch (e, stack) {
      AppLogger.warning(
        'NotificationService: Failed to check battery optimizations: $e',
        tag: 'NotificationService',
        error: e,
        stackTrace: stack,
      );
      return true;
    }
  }

  /// Requests direct battery optimization exemption dialog.
  Future<bool> requestIgnoreBatteryOptimizations() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }
    try {
      final result = await batteryChannel.invokeMethod<bool>(
        'requestIgnoreBatteryOptimizations',
      );
      return result ?? false;
    } catch (e, stack) {
      AppLogger.warning(
        'NotificationService: Failed to request battery optimization exemption: $e',
        tag: 'NotificationService',
        error: e,
        stackTrace: stack,
      );
      return false;
    }
  }

  /// Opens system battery optimization settings for manual user review/exemption.
  Future<bool> openBatteryOptimizationSettings() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }
    try {
      final result = await batteryChannel.invokeMethod<bool>(
        'openBatteryOptimizationSettings',
      );
      return result ?? false;
    } catch (e, stack) {
      AppLogger.warning(
        'NotificationService: Failed to open battery settings: $e',
        tag: 'NotificationService',
        error: e,
        stackTrace: stack,
      );
      return false;
    }
  }

  /// Opens application details settings in Android OS.
  Future<bool> openAppSettings() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }
    try {
      final result = await batteryChannel.invokeMethod<bool>('openAppSettings');
      return result ?? false;
    } catch (e, stack) {
      AppLogger.warning(
        'NotificationService: Failed to open app settings: $e',
        tag: 'NotificationService',
        error: e,
        stackTrace: stack,
      );
      return false;
    }
  }

  Future<bool> requestPermissions({bool requestBatteryExemption = true}) async {
    bool granted = false;

    final androidPlugin = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          fln.AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidPlugin != null) {
      final notifGranted = await androidPlugin.requestNotificationsPermission();

      try {
        final canExact =
            await androidPlugin.canScheduleExactNotifications() ?? false;
        if (!canExact) {
          await androidPlugin.requestExactAlarmsPermission();
        }
      } catch (e, stack) {
        AppLogger.warning(
          'NotificationService: Could not check/request exact alarm permission: $e',
          tag: 'NotificationService',
          error: e,
          stackTrace: stack,
        );
      }

      granted = notifGranted ?? false;

      if (requestBatteryExemption &&
          !kIsWeb &&
          defaultTargetPlatform == TargetPlatform.android) {
        final ignoring = await isIgnoringBatteryOptimizations();
        if (!ignoring) {
          await requestIgnoreBatteryOptimizations();
        }
      }
    }

    final iosPlugin = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          fln.IOSFlutterLocalNotificationsPlugin
        >();

    if (iosPlugin != null) {
      final iosGranted = await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      granted = iosGranted ?? false;
    }

    return granted;
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String channelId = 'immediate_channel',
    String channelName = 'Immediate Notifications',
    String? payload,
  }) async {
    try {
      await flutterLocalNotificationsPlugin.show(
        id: id,
        title: title,
        body: body,
        payload: payload,
        notificationDetails: fln.NotificationDetails(
          android: fln.AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: 'Habit Tracker notifications',
            importance: fln.Importance.max,
            priority: fln.Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: const fln.DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
          linux: const fln.LinuxNotificationDetails(),
        ),
      );
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to show notification: $e',
        tag: 'NotificationService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  Future<void> showTestNotification({
    String title = 'Habit Tracker',
    String body = 'Notifications are working successfully.',
  }) async {
    await showNotification(
      id: 777,
      title: title,
      body: body,
      channelId: 'immediate_channel',
      channelName: 'Immediate Notifications',
      payload: 'test_notification_payload',
    );
  }

  /// Displays a localized social notification (friend request or 1v1 duel event)
  /// on the dedicated `social_channel` using a stable, non-colliding ID.
  Future<void> showSocialNotification({
    required String dedupKey,
    required String title,
    required String body,
    required Map<String, dynamic> payloadData,
  }) async {
    final int notificationId = 100000 + (dedupKey.hashCode & 0x7fffffff) % 100000;
    await showNotification(
      id: notificationId,
      title: title,
      body: body,
      channelId: 'social_channel',
      channelName: 'Social & Challenges',
      payload: jsonEncode(payloadData),
    );
  }

  Future<void> _ensureTimezoneInitialized() async {
    if (tz.local.name == 'UTC' || tz.local.name == 'Etc/UTC') {
      try {
        final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
        final identifier = timeZoneInfo.identifier;
        tz.setLocalLocation(tz.getLocation(identifier));
        AppLogger.debug('NotificationService: Refreshed timezone to $identifier', tag: 'NotificationService');
      } catch (e, stack) {
        AppLogger.warning('NotificationService: Could not refresh timezone: $e', tag: 'NotificationService', error: e, stackTrace: stack);
      }
    }
  }

  Future<void> _precacheNotificationIcons() async {
    await Future.wait([
      renderSvgToNotificationIcon(dailyTargetSvgAsset, 'daily_target'),
      renderSvgToNotificationIcon(streakFlameSvgAsset, 'streak_flame'),
      renderSvgToNotificationIcon(streakUrgentSvgAsset, 'streak_lightning'),
    ]);
  }

  /// Renders an SVG asset into a cached PNG file so Android/iOS notifications
  /// can display crisp, expressive vector artwork as large icons or attachments.
  Future<String?> renderSvgToNotificationIcon(
    String assetPath,
    String cacheName, {
    int size = 128,
  }) async {
    if (kIsWeb) return null;
    if (_cachedIconPaths.containsKey(cacheName)) {
      final cached = _cachedIconPaths[cacheName]!;
      if (File(cached).existsSync()) return cached;
    }

    try {
      final supportDir = await getApplicationSupportDirectory();
      final iconsDir = Directory(p.join(supportDir.path, 'notif_icons'));
      if (!iconsDir.existsSync()) {
        iconsDir.createSync(recursive: true);
      }

      final filePath = p.join(iconsDir.path, '$cacheName.png');
      final file = File(filePath);
      if (file.existsSync()) {
        _cachedIconPaths[cacheName] = filePath;
        return filePath;
      }

      final pictureInfo = await vg.loadPicture(
        SvgAssetLoader(assetPath),
        null,
      );

      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      final srcSize = pictureInfo.size;
      if (srcSize.width > 0 && srcSize.height > 0) {
        canvas.scale(size / srcSize.width, size / srcSize.height);
      }
      canvas.drawPicture(pictureInfo.picture);
      final scaledPicture = recorder.endRecording();
      final image = await scaledPicture.toImage(size, size);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      pictureInfo.picture.dispose();
      scaledPicture.dispose();
      image.dispose();

      if (byteData == null) return null;
      await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
      _cachedIconPaths[cacheName] = filePath;
      return filePath;
    } catch (e, stack) {
      AppLogger.warning(
        'NotificationService: Could not render SVG icon $assetPath: $e',
        tag: 'NotificationService',
        error: e,
        stackTrace: stack,
      );
      return null;
    }
  }

  /// Resolves a notification payload into a route and navigates cleanly.
  /// If the navigator is not mounted yet (cold start), queues it until consumed.
  void handleNotificationPayload(String? payload) {
    final targetRoute = resolveRouteFromPayload(payload);
    if (targetRoute == null) return;

    if (AppRouter.navigatorKey.currentContext == null) {
      _pendingNavigationPayload = payload;
      return;
    }

    _pendingNavigationPayload = null;
    try {
      if (targetRoute == AppRoutes.home) {
        AppRouter.router.go(AppRoutes.home);
      } else {
        AppRouter.router.push(targetRoute);
      }
    } catch (e, stack) {
      AppLogger.warning(
        'NotificationService: Navigation failed for route $targetRoute: $e',
        tag: 'NotificationService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  /// Executes any queued navigation from a cold-start notification tap.
  void consumePendingNavigation() {
    final pending = _pendingNavigationPayload;
    if (pending == null) return;
    if (AppRouter.navigatorKey.currentContext == null) return;
    _pendingNavigationPayload = null;
    handleNotificationPayload(pending);
  }

  @visibleForTesting
  String? resolveRouteFromPayload(String? payload) {
    if (payload == null || payload.trim().isEmpty) return null;
    final trimmed = payload.trim();

    if (trimmed == 'habit_notification_payload' ||
        trimmed == 'test_notification_payload') {
      return AppRoutes.home;
    }

    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map) {
        final explicitRoute = decoded['route']?.toString();
        if (explicitRoute != null && _isSupportedRoute(explicitRoute)) {
          return explicitRoute;
        }
        final type = decoded['type']?.toString();
        if (type == 'friend_request') {
          return '${AppRoutes.leaderboard}?tab=rivals&openRequests=1';
        }
        if (type == 'duel') {
          final duelId = decoded['duelId']?.toString();
          if (duelId != null && duelId.trim().isNotEmpty) {
            final encoded = Uri.encodeQueryComponent(duelId.trim());
            return '${AppRoutes.leaderboard}?scrollTo=duels&duelId=$encoded';
          }
          return '${AppRoutes.leaderboard}?scrollTo=duels';
        }
        if (type == 'streak') {
          return AppRoutes.streak;
        }
        if (type == 'daily' || type == 'habit') {
          return AppRoutes.home;
        }
      }
    } catch (_) {
      if (_isSupportedRoute(trimmed)) {
        return trimmed;
      }
    }

    return AppRoutes.home;
  }

  bool _isSupportedRoute(String route) {
    final path = Uri.tryParse(route)?.path ?? route;
    return path == AppRoutes.home ||
        path == AppRoutes.streak ||
        path == AppRoutes.stats ||
        path == AppRoutes.settings ||
        path == AppRoutes.profile ||
        path == AppRoutes.aiCoach ||
        path == AppRoutes.leaderboard;
  }

  Future<void> scheduleDailyNotification({
    required int id,
    required String title,
    required String body,
    required TimeOfDay time,
    String? payload,
    String? largeIconAssetPath,
    String? largeIconCacheName,
    String? androidSmallIcon,
    bool startTomorrow = false,
    bool useBigText = true,
  }) async {
    await _ensureTimezoneInitialized();
    final scheduledDate = nextInstanceOfTime(
      time.hour,
      time.minute,
      startTomorrow: startTomorrow,
    );
    AppLogger.debug(
      'NotificationService: Scheduling alarm $id for $scheduledDate (tz: ${tz.local.name})',
      tag: 'NotificationService',
    );

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final isIgnoring = await isIgnoringBatteryOptimizations();
      if (!isIgnoring) {
        AppLogger.warning(
          'NotificationService: Battery optimization is active. Exact alarms may be suppressed by OEM systems.',
          tag: 'NotificationService',
        );
      }
    }

    String? largeIconPath;
    if (largeIconAssetPath != null && largeIconCacheName != null) {
      largeIconPath = await renderSvgToNotificationIcon(
        largeIconAssetPath,
        largeIconCacheName,
      );
    }

    final notificationDetails = fln.NotificationDetails(
      android: fln.AndroidNotificationDetails(
        'daily_reminder_channel',
        'Daily Reminders',
        channelDescription: 'Daily reminders for your habits',
        importance: fln.Importance.max,
        priority: fln.Priority.high,
        icon: androidSmallIcon ?? '@mipmap/ic_launcher',
        largeIcon: largeIconPath != null
            ? fln.FilePathAndroidBitmap(largeIconPath)
            : null,
        styleInformation: useBigText
            ? fln.BigTextStyleInformation(body, contentTitle: title)
            : null,
        playSound: true,
        enableVibration: true,
        channelShowBadge: true,
      ),
      iOS: fln.DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        attachments: largeIconPath != null
            ? [fln.DarwinNotificationAttachment(largeIconPath)]
            : null,
      ),
      linux: const fln.LinuxNotificationDetails(),
    );

    final androidPlugin = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          fln.AndroidFlutterLocalNotificationsPlugin
        >();

    bool canExact = true;
    if (androidPlugin != null) {
      try {
        canExact = await androidPlugin.canScheduleExactNotifications() ?? false;
      } catch (e, stack) {
        AppLogger.warning(
          'Failed to query exact notification scheduling permission',
          tag: 'NotificationService',
          error: e,
          stackTrace: stack,
        );
        canExact = false;
      }
    }

    final preferredMode = canExact
        ? fln.AndroidScheduleMode.exactAllowWhileIdle
        : fln.AndroidScheduleMode.inexactAllowWhileIdle;
    final effectivePayload = payload ?? jsonEncode({'type': 'daily'});

    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: notificationDetails,
        androidScheduleMode: preferredMode,
        matchDateTimeComponents: fln.DateTimeComponents.time,
        payload: effectivePayload,
      );
      AppLogger.debug(
        'NotificationService: Scheduled $id successfully with mode $preferredMode',
        tag: 'NotificationService',
      );
    } catch (e, stack) {
      AppLogger.warning(
        'Failed with exactAllowWhileIdle, falling back to inexact: $e',
        tag: 'NotificationService',
        error: e,
        stackTrace: stack,
      );
      try {
        await flutterLocalNotificationsPlugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: scheduledDate,
          notificationDetails: notificationDetails,
          androidScheduleMode: fln.AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: fln.DateTimeComponents.time,
          payload: effectivePayload,
        );
        AppLogger.debug(
          'NotificationService: Fallback scheduled $id successfully.',
          tag: 'NotificationService',
        );
      } catch (fallbackError, fallbackStack) {
        AppLogger.error(
          'Failed to schedule notification $id: $fallbackError',
          tag: 'NotificationService',
          error: fallbackError,
          stackTrace: fallbackStack,
        );
      }
    }
  }

  /// Schedules the 2-stage Streak Saver alerts at 9:00 PM and 10:00 PM
  /// using distinct messages and expressive SVG artwork.
  /// When [skipToday] is true (all habits completed), cancels today's alerts
  /// and arms them starting tomorrow.
  Future<void> scheduleStreakSaverNotifications({
    required String stage1Title,
    required String stage1Body,
    required String stage2Title,
    required String stage2Body,
    bool skipToday = false,
  }) async {
    await cancelStreakSaverNotifications();

    await scheduleDailyNotification(
      id: streakStage1Id,
      title: stage1Title,
      body: stage1Body,
      time: const TimeOfDay(hour: 21, minute: 0),
      payload: jsonEncode({'type': 'streak', 'stage': 1}),
      largeIconAssetPath: streakFlameSvgAsset,
      largeIconCacheName: 'streak_flame',
      androidSmallIcon: '@drawable/ic_notif_streak',
      startTomorrow: skipToday,
    );

    await scheduleDailyNotification(
      id: streakStage2Id,
      title: stage2Title,
      body: stage2Body,
      time: const TimeOfDay(hour: 22, minute: 0),
      payload: jsonEncode({'type': 'streak', 'stage': 2}),
      largeIconAssetPath: streakUrgentSvgAsset,
      largeIconCacheName: 'streak_lightning',
      androidSmallIcon: '@drawable/ic_notif_streak',
      startTomorrow: skipToday,
    );
  }

  Future<void> cancelStreakSaverNotifications() async {
    await cancelNotification(streakStage1Id);
    await cancelNotification(streakStage2Id);
  }

  @visibleForTesting
  tz.TZDateTime nextInstanceOfTime(
    int hour,
    int minute, {
    bool startTomorrow = false,
    tz.TZDateTime? nowOverride,
  }) {
    final local = tz.local;
    final now = nowOverride ?? tz.TZDateTime.now(local);

    tz.TZDateTime scheduledDate = tz.TZDateTime(
      local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (startTomorrow || !scheduledDate.isAfter(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  Future<void> cancelNotification(int id) async {
    try {
      await flutterLocalNotificationsPlugin.cancel(id: id);
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to cancel notification $id: $e',
        tag: 'NotificationService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  Future<void> cancelAllNotifications() async {
    try {
      await flutterLocalNotificationsPlugin.cancelAll();
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to cancel all notifications: $e',
        tag: 'NotificationService',
        error: e,
        stackTrace: stack,
      );
    }
  }
}
