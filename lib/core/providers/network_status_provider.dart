import 'dart:async';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Represents current internet reachability state.
class NetworkStatusState {
  final bool isOnline;
  final bool isChecking;
  final DateTime? lastCheckedAt;

  const NetworkStatusState({
    this.isOnline = true,
    this.isChecking = false,
    this.lastCheckedAt,
  });

  NetworkStatusState copyWith({
    bool? isOnline,
    bool? isChecking,
    DateTime? lastCheckedAt,
  }) {
    return NetworkStatusState(
      isOnline: isOnline ?? this.isOnline,
      isChecking: isChecking ?? this.isChecking,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
    );
  }
}

/// Abstract probe to allow deterministic testing without real DNS lookups.
abstract interface class NetworkReachabilityProbe {
  Future<bool> hasInternetConnection();
}

class DefaultNetworkReachabilityProbe implements NetworkReachabilityProbe {
  const DefaultNetworkReachabilityProbe();

  @override
  Future<bool> hasInternetConnection() async {
    if (Platform.environment.containsKey('FLUTTER_TEST')) {
      return true;
    }
    try {
      final result = await InternetAddress.lookup(
        'clients3.google.com',
      ).timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}

final networkReachabilityProbeProvider = Provider<NetworkReachabilityProbe>((
  ref,
) {
  return const DefaultNetworkReachabilityProbe();
});

/// Monitors internet reachability and supports manual/periodic re-checks.
class NetworkStatusNotifier extends Notifier<NetworkStatusState> {
  Future<bool>? _inFlightCheck;

  @override
  NetworkStatusState build() {
    unawaited(Future.microtask(checkConnection));
    return const NetworkStatusState(isOnline: true, isChecking: false);
  }

  Future<bool> checkConnection() {
    final active = _inFlightCheck;
    if (active != null) return active;

    final future = _performCheck();
    _inFlightCheck = future;
    return future;
  }

  Future<bool> _performCheck() async {
    try {
      state = state.copyWith(isChecking: true);
      final probe = ref.read(networkReachabilityProbeProvider);
      final online = await probe.hasInternetConnection();
      if (ref.mounted) {
        state = NetworkStatusState(
          isOnline: online,
          isChecking: false,
          lastCheckedAt: DateTime.now(),
        );
      }
      return online;
    } finally {
      _inFlightCheck = null;
    }
  }

  void setOnlineForTest(bool isOnline) {
    state = state.copyWith(
      isOnline: isOnline,
      isChecking: false,
      lastCheckedAt: DateTime.now(),
    );
  }
}

final networkStatusProvider =
    NotifierProvider<NetworkStatusNotifier, NetworkStatusState>(
      NetworkStatusNotifier.new,
    );
