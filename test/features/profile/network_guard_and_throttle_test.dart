import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/components/build_error_screen.dart';
import 'package:habit_tracker/core/components/network_guard_wrapper.dart';
import 'package:habit_tracker/core/providers/network_status_provider.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';

class _FakeOfflineProbe implements NetworkReachabilityProbe {
  bool online;
  int checkCount = 0;

  _FakeOfflineProbe({required this.online});

  @override
  Future<bool> hasInternetConnection() async {
    checkCount++;
    return online;
  }
}

void main() {
  Widget wrapWithApp({
    required NetworkReachabilityProbe probe,
    required Widget child,
  }) {
    return ProviderScope(
      overrides: [
        networkReachabilityProbeProvider.overrideWithValue(probe),
      ],
      child: MaterialApp(
        localizationsDelegates: const [S.delegate],
        supportedLocales: S.delegate.supportedLocales,
        home: Scaffold(body: child),
      ),
    );
  }

  testWidgets(
    'NetworkGuardWrapper shows ErrorView when offline and no cached data',
    (tester) async {
      final probe = _FakeOfflineProbe(online: false);
      await tester.pumpWidget(
        wrapWithApp(
          probe: probe,
          child: const NetworkGuardWrapper(
            hasCachedData: false,
            child: Text('Protected Content'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Protected Content'), findsNothing);
    },
  );

  testWidgets(
    'NetworkGuardWrapper shows offline banner alongside cached child when offline',
    (tester) async {
      final probe = _FakeOfflineProbe(online: false);
      var retried = false;
      await tester.pumpWidget(
        wrapWithApp(
          probe: probe,
          child: NetworkGuardWrapper(
            hasCachedData: true,
            onRetry: () => retried = true,
            child: const Text('Cached Leaderboard'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cached Leaderboard'), findsOneWidget);
      expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);

      // Simulate network restored and tap retry
      probe.online = true;
      await tester.tap(find.text(S.current.retry));
      await tester.pumpAndSettle();

      expect(retried, isTrue);
      expect(find.byIcon(Icons.wifi_off_rounded), findsNothing);
    },
  );
}
