import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';

class AnalyticsService {
  FirebaseAnalytics? _analyticsInstance;

  AnalyticsService({FirebaseAnalytics? analytics})
      : _analyticsInstance = analytics;

  FirebaseAnalytics get analytics {
    try {
      return _analyticsInstance ??= FirebaseAnalytics.instance;
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to get FirebaseAnalytics instance',
        tag: 'AnalyticsService',
        error: e,
        stackTrace: stack,
      );
      rethrow;
    }
  }

  FirebaseAnalyticsObserver? getObserver() {
    try {
      return FirebaseAnalyticsObserver(analytics: analytics);
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to create FirebaseAnalyticsObserver',
        tag: 'AnalyticsService',
        error: e,
        stackTrace: stack,
      );
      return null;
    }
  }

  TimeTrackerObserver getTimeTrackerObserver() {
    return TimeTrackerObserver(this);
  }

  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    try {
      await analytics.logEvent(name: name, parameters: parameters);
    } catch (e, stack) {
      AppLogger.debug(
        'Failed to log event "$name": $e',
        tag: 'AnalyticsService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  Future<void> logTap(double x, double y, String currentRoute) async {
    await logEvent(
      'screen_tap',
      parameters: {
        'x_coordinate': x,
        'y_coordinate': y,
        'route_name': currentRoute,
      },
    );
  }

  Future<void> logTimeSpent(String screenName, int seconds) async {
    await logEvent(
      'page_time_spent',
      parameters: {
        'screen_name': screenName,
        'duration_seconds': seconds,
      },
    );
  }

  Future<void> logScreenView(String screenName, {String? screenClass}) async {
    try {
      await analytics.logScreenView(
        screenName: screenName,
        screenClass: screenClass,
      );
    } catch (e, stack) {
      AppLogger.debug(
        'Failed to log screen view for "$screenName": $e',
        tag: 'AnalyticsService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  Future<void> logLogin(String loginMethod) async {
    try {
      await analytics.logLogin(loginMethod: loginMethod);
    } catch (e, stack) {
      AppLogger.debug(
        'Failed to log login: $e',
        tag: 'AnalyticsService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  Future<void> logSignUp(String signUpMethod) async {
    try {
      await analytics.logSignUp(signUpMethod: signUpMethod);
    } catch (e, stack) {
      AppLogger.debug(
        'Failed to log signUp: $e',
        tag: 'AnalyticsService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  Future<void> setUserId(String id) async {
    try {
      await analytics.setUserId(id: id);
    } catch (e, stack) {
      AppLogger.debug(
        'Failed to set user ID: $e',
        tag: 'AnalyticsService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  Future<void> setUserProperty(String name, String value) async {
    try {
      await analytics.setUserProperty(name: name, value: value);
    } catch (e, stack) {
      AppLogger.debug(
        'Failed to set user property "$name": $e',
        tag: 'AnalyticsService',
        error: e,
        stackTrace: stack,
      );
    }
  }
}

class TimeTrackerObserver extends RouteObserver<PageRoute<dynamic>> {
  final AnalyticsService analyticsService;
  final Map<String, DateTime> _routeStartTime = {};

  TimeTrackerObserver(this.analyticsService);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (route.settings.name != null) {
      _routeStartTime[route.settings.name!] = DateTime.now();
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _logTimeSpent(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (oldRoute != null) {
      _logTimeSpent(oldRoute);
    }
    if (newRoute?.settings.name != null) {
      _routeStartTime[newRoute!.settings.name!] = DateTime.now();
    }
  }

  void _logTimeSpent(Route<dynamic> route) {
    if (route.settings.name != null &&
        _routeStartTime.containsKey(route.settings.name)) {
      final startTime = _routeStartTime[route.settings.name]!;
      final duration = DateTime.now().difference(startTime).inSeconds;

      if (duration > 0) {
        analyticsService.logTimeSpent(route.settings.name!, duration);
      }

      _routeStartTime.remove(route.settings.name);
    }
  }
}
