import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/components/build_error_screen.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/services/analytics_service.dart';
import '../utils/app_logger.dart';
import 'package:habit_tracker/features/about/presentation/page/about_page.dart';
import 'package:habit_tracker/features/ai_chat/presentation/pages/ai_chat_page.dart';
import 'package:habit_tracker/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:habit_tracker/features/auth/presentation/pages/login_page.dart';
import 'package:habit_tracker/features/auth/presentation/widgets/auth_wrapper.dart';
import 'package:habit_tracker/features/generate_plan/presentation/pages/category_selection_screen.dart';
import 'package:habit_tracker/features/generate_plan/presentation/pages/plan_result_screen.dart';
import 'package:habit_tracker/features/generate_plan/presentation/pages/questionnaire_screen.dart';
import 'package:habit_tracker/features/habitstats/presentation/pages/habit_stats_page.dart';
import 'package:habit_tracker/features/home/presentation/pages/home_screen.dart';
import 'package:habit_tracker/features/profile/presentation/pages/leaderboard_page.dart';
import 'package:habit_tracker/features/profile/presentation/pages/profile_page.dart';
import 'package:habit_tracker/features/profile/presentation/pages/streak_journey_page.dart';
import 'package:habit_tracker/features/setting/presentation/pages/settings_page.dart';
import 'package:habit_tracker/features/theme/presentation/pages/theme_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return AppRouter.router;
});

class AppRouter {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static final AnalyticsService _analytics = AnalyticsService();

  static GoRouter? _router;
  static GoRouter get router => _router ??= _createRouter();

  /// Clears cached router instance for test isolation.
  @visibleForTesting
  static void resetRouterForTesting() {
    _router = null;
  }

  static Page<dynamic> _buildPageWithTransition({
    required GoRouterState state,
    required Widget child,
  }) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curve = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curve,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.04, 0),
              end: Offset.zero,
            ).animate(curve),
            child: child,
          ),
        );
      },
    );
  }

  static GoRouter _createRouter() {
    return GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: AppRoutes.root,
      errorPageBuilder: (context, state) {
        AppLogger.warning(
          'Routing navigation error for uri: ${state.uri}',
          tag: 'AppRouter',
          error: state.error,
        );
        return _buildPageWithTransition(
          state: state,
          child: Scaffold(
            body: SafeArea(
              child: Center(
                child: ErrorView(
                  title: 'Page Not Found',
                  errorMessage: kReleaseMode
                      ? 'The requested page could not be found.'
                      : (state.error?.toString() ?? 'Route not found: ${state.uri}'),
                  onRetry: () => context.go(AppRoutes.home),
                ),
              ),
            ),
          ),
        );
      },
      observers: [
        ?_analytics.getObserver(),
        _analytics.getTimeTrackerObserver(),
      ],
      routes: [
        GoRoute(
          path: AppRoutes.root,
          name: AppRoutes.root,
          pageBuilder: (context, state) => _buildPageWithTransition(
            state: state,
            child: const AuthWrapper(),
          ),
        ),
        GoRoute(
          path: AppRoutes.home,
          name: AppRoutes.home,
          pageBuilder: (context, state) => _buildPageWithTransition(
            state: state,
            child: const HomeScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.login,
          name: AppRoutes.login,
          pageBuilder: (context, state) => _buildPageWithTransition(
            state: state,
            child: const LoginPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.forgotPassword,
          name: AppRoutes.forgotPassword,
          pageBuilder: (context, state) => _buildPageWithTransition(
            state: state,
            child: const ForgotPasswordPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.stats,
          name: AppRoutes.stats,
          pageBuilder: (context, state) => _buildPageWithTransition(
            state: state,
            child: const HabitStatsPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.theme,
          name: AppRoutes.theme,
          pageBuilder: (context, state) => _buildPageWithTransition(
            state: state,
            child: const ThemePage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.aiCoach,
          name: AppRoutes.aiCoach,
          pageBuilder: (context, state) => _buildPageWithTransition(
            state: state,
            child: const AiChatPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.settings,
          name: AppRoutes.settings,
          pageBuilder: (context, state) => _buildPageWithTransition(
            state: state,
            child: const SettingsPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.profile,
          name: AppRoutes.profile,
          pageBuilder: (context, state) => _buildPageWithTransition(
            state: state,
            child: const ProfilePage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.leaderboard,
          name: AppRoutes.leaderboard,
          pageBuilder: (context, state) {
            final tabParam = state.uri.queryParameters['tab'];
            final int? initialTab =
                tabParam == 'rivals' ? 3 : int.tryParse(tabParam ?? '');
            final openRequests =
                state.uri.queryParameters['openRequests'] == '1' ||
                state.uri.queryParameters['openRequests'] == 'true';
            final scrollToDuels =
                state.uri.queryParameters['scrollTo'] == 'duels';
            final highlightDuelId = state.uri.queryParameters['duelId'];

            return _buildPageWithTransition(
              state: state,
              child: LeaderboardPage(
                initialTab: initialTab,
                openFriendRequestsOnStart: openRequests,
                scrollToDuelsOnStart: scrollToDuels,
                highlightDuelId: highlightDuelId,
              ),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.streak,
          name: AppRoutes.streak,
          pageBuilder: (context, state) => _buildPageWithTransition(
            state: state,
            child: const StreakJourneyPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.categorySelection,
          name: AppRoutes.categorySelection,
          pageBuilder: (context, state) => _buildPageWithTransition(
            state: state,
            child: const CategorySelectionScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.questionnaire,
          name: AppRoutes.questionnaire,
          pageBuilder: (context, state) => _buildPageWithTransition(
            state: state,
            child: const QuestionnaireScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.result,
          name: AppRoutes.result,
          pageBuilder: (context, state) => _buildPageWithTransition(
            state: state,
            child: const PlanResultScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.about,
          name: AppRoutes.about,
          pageBuilder: (context, state) => _buildPageWithTransition(
            state: state,
            child: const AboutPage(),
          ),
        ),
      ],
    );
  }
}
