import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:habit_tracker/core/init/app_initializer.dart';
import 'package:habit_tracker/core/services/notification_service.dart';
import '../utils/app_logger.dart';

/// Top-level background message handler required by Firebase Messaging.
/// Must be annotated with @pragma('vm:entry-point') to prevent tree shaking.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (e, stack) {
    AppLogger.info(
      'Firebase already initialized or background init skipped: $e',
      tag: 'FcmService',
      error: e,
      stackTrace: stack,
    );
  }
  AppLogger.debug(
    'Handling background FCM message: ${message.messageId}',
    tag: 'FcmService',
  );
}

class FcmService {
  static FcmService get to => AppInitializer.fcmService ?? FcmService();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  String? fcmToken;
  bool hasPermission = false;

  Future<FcmService> init() async {
    // Only proceed on supported platforms (Android, iOS, Web, macOS)
    if (kIsWeb ||
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      await _setupFcm();
    }
    return this;
  }

  Future<void> _setupFcm() async {
    try {
      // 1. Request permissions (Android 13+ and iOS)
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      hasPermission =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;

      // 2. Set foreground presentation options
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // 3. Get FCM token with timeout to prevent hanging on flaky networks
      try {
        final token = await _messaging
            // ignore: deprecated_member_use
            .getToken()
            .timeout(const Duration(seconds: 4));
        if (token != null) {
          fcmToken = token;
          AppLogger.debug('FCM Token: $token', tag: 'FcmService');
          await syncTokenToFirestore(token);
        }
      } catch (e, stack) {
        AppLogger.warning(
          'FCM Token retrieval skipped or timed out: $e',
          tag: 'FcmService',
          error: e,
          stackTrace: stack,
        );
      }

      // 4. Listen for token refresh
      // ignore: deprecated_member_use
      _messaging.onTokenRefresh.listen((newToken) async {
        fcmToken = newToken;
        AppLogger.debug('FCM Token refreshed: $newToken', tag: 'FcmService');
        await syncTokenToFirestore(newToken);
      });

      // 5. Subscribe to broadcast topics with timeout
      try {
        await Future.wait([
          _messaging
              .subscribeToTopic('all_users')
              .timeout(const Duration(seconds: 4)),
          _messaging
              .subscribeToTopic('habits')
              .timeout(const Duration(seconds: 4)),
        ]);
      } catch (e, stack) {
        AppLogger.warning(
          'Failed to subscribe to topics: $e',
          tag: 'FcmService',
          error: e,
          stackTrace: stack,
        );
      }

      // 6. Foreground message listener (Show in-app local notification)
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        AppLogger.debug(
          'FCM Foreground message received: ${message.messageId}',
          tag: 'FcmService',
        );
        final notification = message.notification;
        if (notification != null) {
          NotificationService().showNotification(
            id: message.hashCode,
            title: notification.title ?? 'Habit Tracker',
            body: notification.body ?? '',
            channelId: 'fcm_channel',
            channelName: 'Firebase Notifications',
            payload: jsonEncode(message.data),
          );
        }
      });

      // 7. Notification tap handling when app is in background
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        AppLogger.debug(
          'App opened from background via notification: ${message.data}',
          tag: 'FcmService',
        );
        NotificationService().handleNotificationPayload(
          jsonEncode(message.data),
        );
      });

      // 8. Notification tap handling when app was terminated
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        AppLogger.debug(
          'App opened from terminated state via notification: ${initialMessage.data}',
          tag: 'FcmService',
        );
        NotificationService().handleNotificationPayload(
          jsonEncode(initialMessage.data),
        );
      }
    } catch (e, stack) {
      AppLogger.error(
        'Error setting up FCM: $e',
        tag: 'FcmService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  /// Syncs FCM Token to Firestore under the current user's profile
  Future<void> syncTokenToFirestore([String? tokenToSync]) async {
    final token = tokenToSync ?? fcmToken;
    if (token == null) return;

    try {
      final firestoreService = AppInitializer.firestoreService;
      if (firestoreService != null && firestoreService.isUserLoggedIn) {
        await firestoreService.saveFcmToken(token);
      }
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to sync FCM token to Firestore: $e',
        tag: 'FcmService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  /// Removes FCM Token on logout
  Future<void> clearTokenFromFirestore() async {
    try {
      final firestoreService = AppInitializer.firestoreService;
      if (firestoreService != null && firestoreService.isUserLoggedIn) {
        await firestoreService.removeFcmToken();
      }
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to clear FCM token from Firestore: $e',
        tag: 'FcmService',
        error: e,
        stackTrace: stack,
      );
    }
  }
}
