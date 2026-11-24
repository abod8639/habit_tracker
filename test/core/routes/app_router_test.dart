import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/components/build_error_screen.dart';
import 'package:habit_tracker/core/routes/app_router.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    AppRouter.resetRouterForTesting();
  });

  group('AppRouter Route & Error Configuration', () {
    test('initializes with root initial location', () {
      final router = AppRouter.router;
      expect(router, isNotNull);
      expect(router.routeInformationProvider.value.uri.path, equals(AppRoutes.root));
    });

    test('routerProvider provides the configured GoRouter singleton', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final router = container.read(routerProvider);
      expect(router, equals(AppRouter.router));
    });

    testWidgets('displays ErrorView fallback when navigating to unknown route', (tester) async {
      final router = AppRouter.router;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: const [
              S.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: S.delegate.supportedLocales,
          ),
        ),
      );

      // Navigate to nonexistent route
      router.go('/non-existent-unknown-page-123');
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Page Not Found'), findsOneWidget);
    });
  });
}
