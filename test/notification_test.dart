import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/providers/core_providers.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/services/notification_service.dart';
import 'package:habit_tracker/features/setting/data/datasources/settings_storage.dart';
import 'package:habit_tracker/features/setting/domain/repositories/setting_repository.dart';
import 'package:habit_tracker/features/setting/presentation/providers/setting_providers.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class _ScheduledCall {
  final int id;
  final String title;
  final String body;
  final TimeOfDay time;
  final String? payload;
  final String? largeIconAssetPath;
  final String? androidSmallIcon;
  final bool startTomorrow;

  const _ScheduledCall({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    this.payload,
    this.largeIconAssetPath,
    this.androidSmallIcon,
    required this.startTomorrow,
  });
}

class _FakeNotificationService extends NotificationService {
  _FakeNotificationService() : super.forTesting();

  final List<_ScheduledCall> scheduledCalls = [];
  final List<int> cancelledIds = [];
  bool cancelledAll = false;

  @override
  Future<bool> isIgnoringBatteryOptimizations() async => true;

  @override
  Future<bool> requestPermissions({bool requestBatteryExemption = true}) async =>
      true;

  @override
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
    scheduledCalls.add(
      _ScheduledCall(
        id: id,
        title: title,
        body: body,
        time: time,
        payload: payload,
        largeIconAssetPath: largeIconAssetPath,
        androidSmallIcon: androidSmallIcon,
        startTomorrow: startTomorrow,
      ),
    );
  }

  @override
  Future<void> cancelNotification(int id) async {
    cancelledIds.add(id);
  }

  @override
  Future<void> cancelAllNotifications() async {
    cancelledAll = true;
  }
}

class _FakeSettingsStorage implements SettingsStorage {
  bool streakEnabled = true;

  @override
  bool get isStreakNotificationEnabled => streakEnabled;

  @override
  Future<void> setStreakNotificationEnabled(bool enabled) async {
    streakEnabled = enabled;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSettingRepository implements SettingRepository {
  bool enabled = true;
  TimeOfDay? time = const TimeOfDay(hour: 9, minute: 0);

  @override
  Future<Either<Failure, bool>> isNotificationEnabled() async => Right(enabled);

  @override
  Future<Either<Failure, void>> setNotificationEnabled(bool e) async {
    enabled = e;
    return const Right(null);
  }

  @override
  Future<Either<Failure, TimeOfDay?>> getNotificationTime() async =>
      Right(time);

  @override
  Future<Either<Failure, void>> setNotificationTime(TimeOfDay t) async {
    time = t;
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final emojiRegex = RegExp(
    r'[\u{1F300}-\u{1F5FF}\u{1F600}-\u{1F64F}\u{1F680}-\u{1F6FF}\u{1F700}-\u{1F77F}\u{1F780}-\u{1F7FF}\u{1F800}-\u{1F8FF}\u{1F900}-\u{1F9FF}\u{1FA00}-\u{1FA6F}\u{1FA70}-\u{1FAFF}\u{2600}-\u{26FF}\u{2700}-\u{27BF}]',
    unicode: true,
  );

  group('NotificationService Tests', () {
    test('NotificationService is a singleton instance', () {
      final service1 = NotificationService();
      final service2 = NotificationService();
      expect(identical(service1, service2), true);
    });

    test('NotificationService initializes without crashing', () {
      final service = NotificationService();
      expect(service.flutterLocalNotificationsPlugin, isNotNull);
    });

    test('Timezone inspection', () {
      tz.initializeTimeZones();
      final location = tz.getLocation('Africa/Cairo');
      tz.setLocalLocation(location);
      expect(tz.local.name, equals('Africa/Cairo'));
      final nowTz = tz.TZDateTime.now(tz.local);
      expect([2, 3].contains(nowTz.timeZoneOffset.inHours), isTrue);
    });

    test('nextInstanceOfTime handles today, rollover, and startTomorrow', () {
      tz.initializeTimeZones();
      final cairo = tz.getLocation('Africa/Cairo');
      tz.setLocalLocation(cairo);

      final service = NotificationService();
      final now8Pm = tz.TZDateTime(cairo, 2026, 11, 27, 20, 0);

      // 9:00 PM today is still ahead
      final ninePm = service.nextInstanceOfTime(21, 0, nowOverride: now8Pm);
      expect(ninePm, equals(tz.TZDateTime(cairo, 2026, 11, 27, 21, 0)));

      // startTomorrow skips today even at 8:00 PM
      final ninePmTomorrow = service.nextInstanceOfTime(
        21,
        0,
        startTomorrow: true,
        nowOverride: now8Pm,
      );
      expect(
        ninePmTomorrow,
        equals(tz.TZDateTime(cairo, 2026, 11, 28, 21, 0)),
      );

      // 8:00 PM exact match or past time rolls over to tomorrow
      final eightPmRollover = service.nextInstanceOfTime(
        20,
        0,
        nowOverride: now8Pm,
      );
      expect(
        eightPmRollover,
        equals(tz.TZDateTime(cairo, 2026, 11, 28, 20, 0)),
      );
    });

    test('resolveRouteFromPayload resolves streak, daily, and custom routes', () {
      final service = NotificationService();

      expect(
        service.resolveRouteFromPayload(
          jsonEncode({'type': 'streak', 'stage': 1}),
        ),
        AppRoutes.streak,
      );
      expect(
        service.resolveRouteFromPayload(
          jsonEncode({'type': 'streak', 'stage': 2}),
        ),
        AppRoutes.streak,
      );
      expect(
        service.resolveRouteFromPayload(jsonEncode({'type': 'daily'})),
        AppRoutes.home,
      );
      expect(
        service.resolveRouteFromPayload(jsonEncode({'route': AppRoutes.stats})),
        AppRoutes.stats,
      );
      expect(service.resolveRouteFromPayload(''), isNull);
      expect(service.resolveRouteFromPayload(null), isNull);
    });
  });

  group('Smart & 2-Stage Streak Saver Sync Tests', () {
    setUp(() async {
      Intl.defaultLocale = 'ar';
      await S.load(const Locale('ar'));
    });

    test(
      'Schedules smart daily reminder and 2-stage Streak Saver (9 PM & 10 PM) with SVG artwork and distinct messages',
      () async {
        final fakeService = _FakeNotificationService();
        final fakeRepo = _FakeSettingRepository();
        final fakeStorage = _FakeSettingsStorage();

        final container = ProviderContainer(
          overrides: [
            notificationServiceProvider.overrideWithValue(fakeService),
            settingRepositoryProvider.overrideWithValue(fakeRepo),
            settingsStorageServiceProvider.overrideWithValue(fakeStorage),
          ],
        );
        addTearDown(container.dispose);

        // Allow _loadSettings microtask to settle
        container.read(notificationNotifierProvider);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        fakeService.scheduledCalls.clear();

        await container
            .read(notificationNotifierProvider.notifier)
            .syncWithHabits(remainingCount: 3, totalCount: 5);

        expect(fakeService.scheduledCalls.length, 3);

        final dailyCall = fakeService.scheduledCalls.firstWhere(
          (c) => c.id == NotificationService.dailyReminderId,
        );
        final stage1Call = fakeService.scheduledCalls.firstWhere(
          (c) => c.id == NotificationService.streakStage1Id,
        );
        final stage2Call = fakeService.scheduledCalls.firstWhere(
          (c) => c.id == NotificationService.streakStage2Id,
        );

        // Daily reminder uses smart content + target SVG
        expect(dailyCall.body, S.current.dailyReminderPendingTasks(3));
        expect(
          dailyCall.largeIconAssetPath,
          NotificationService.dailyTargetSvgAsset,
        );
        expect(dailyCall.startTomorrow, isFalse);

        // Stage 1: 9:00 PM with streak_flame.svg
        expect(stage1Call.time, const TimeOfDay(hour: 21, minute: 0));
        expect(
          stage1Call.largeIconAssetPath,
          NotificationService.streakFlameSvgAsset,
        );
        expect(stage1Call.androidSmallIcon, '@drawable/ic_notif_streak');
        expect(stage1Call.startTomorrow, isFalse);
        expect(stage1Call.body, contains('3'));

        // Stage 2: 10:00 PM with lightning.svg and DIFFERENT urgent message
        expect(stage2Call.time, const TimeOfDay(hour: 22, minute: 0));
        expect(
          stage2Call.largeIconAssetPath,
          NotificationService.streakUrgentSvgAsset,
        );
        expect(stage2Call.androidSmallIcon, '@drawable/ic_notif_streak');
        expect(stage2Call.startTomorrow, isFalse);
        expect(stage2Call.title, isNot(equals(stage1Call.title)));
        expect(stage2Call.body, isNot(equals(stage1Call.body)));

        // Ensure zero emojis in notification text
        for (final call in fakeService.scheduledCalls) {
          expect(emojiRegex.hasMatch(call.title), isFalse);
          expect(emojiRegex.hasMatch(call.body), isFalse);
        }
      },
    );

    test(
      'Cancels today Streak Saver alerts and arms tomorrow when all habits are completed',
      () async {
        final fakeService = _FakeNotificationService();
        final fakeRepo = _FakeSettingRepository();
        final fakeStorage = _FakeSettingsStorage();

        final container = ProviderContainer(
          overrides: [
            notificationServiceProvider.overrideWithValue(fakeService),
            settingRepositoryProvider.overrideWithValue(fakeRepo),
            settingsStorageServiceProvider.overrideWithValue(fakeStorage),
          ],
        );
        addTearDown(container.dispose);

        container.read(notificationNotifierProvider);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        fakeService.scheduledCalls.clear();
        fakeService.cancelledIds.clear();

        await container
            .read(notificationNotifierProvider.notifier)
            .syncWithHabits(remainingCount: 0, totalCount: 5);

        expect(
          fakeService.cancelledIds,
          containsAll([
            NotificationService.streakStage1Id,
            NotificationService.streakStage2Id,
          ]),
        );

        final stage1 = fakeService.scheduledCalls.firstWhere(
          (c) => c.id == NotificationService.streakStage1Id,
        );
        final stage2 = fakeService.scheduledCalls.firstWhere(
          (c) => c.id == NotificationService.streakStage2Id,
        );
        expect(stage1.startTomorrow, isTrue);
        expect(stage2.startTomorrow, isTrue);
      },
    );

    test(
      'English streak warning messages are distinct and emoji-free',
      () async {
        Intl.defaultLocale = 'en';
        await S.load(const Locale('en'));

        expect(
          S.current.streakWarning9PmTitle,
          isNot(equals(S.current.streakWarning10PmTitle)),
        );
        expect(
          S.current.streakWarning9PmBody(2),
          isNot(equals(S.current.streakWarning10PmBody)),
        );
        expect(emojiRegex.hasMatch(S.current.streakWarning9PmTitle), isFalse);
        expect(emojiRegex.hasMatch(S.current.streakWarning9PmBody(2)), isFalse);
        expect(emojiRegex.hasMatch(S.current.streakWarning10PmTitle), isFalse);
        expect(emojiRegex.hasMatch(S.current.streakWarning10PmBody), isFalse);
      },
    );
  });
}
