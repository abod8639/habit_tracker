import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/app_logger.dart';

/// Global Riverpod ProviderObserver capturing uncaught provider failures centrally.
base class AppProviderObserver extends ProviderObserver {
  const AppProviderObserver();

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    AppLogger.error(
      'Provider failure in ${context.provider.name ?? context.provider.runtimeType}',
      tag: 'ProviderObserver',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
