import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/components/build_error_screen.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/providers/network_status_provider.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:habit_tracker/core/utils/click_throttler.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable wrapper that guards internet-dependent views and actions.
///
/// - When [hasCachedData] is `false` and the device is offline, renders [ErrorView]
///   with a throttled retry action.
/// - When [hasCachedData] is `true` and the device is offline, keeps [child]
///   visible and displays a non-blocking offline banner with a retry button.
class NetworkGuardWrapper extends ConsumerStatefulWidget {
  final Widget child;
  final bool hasCachedData;
  final bool requiresInternet;
  final VoidCallback? onRetry;
  final String? offlineMessage;

  const NetworkGuardWrapper({
    super.key,
    required this.child,
    this.hasCachedData = true,
    this.requiresInternet = true,
    this.onRetry,
    this.offlineMessage,
  });

  @override
  ConsumerState<NetworkGuardWrapper> createState() =>
      _NetworkGuardWrapperState();
}

class _NetworkGuardWrapperState extends ConsumerState<NetworkGuardWrapper> {
  final ClickThrottler _retryThrottler = ClickThrottler(
    duration: const Duration(milliseconds: 800),
  );

  @override
  void dispose() {
    _retryThrottler.dispose();
    super.dispose();
  }

  Future<void> _handleRetry() async {
    await _retryThrottler.runAsync(() async {
      final online = await ref
          .read(networkStatusProvider.notifier)
          .checkConnection();
      if (!mounted) return;
      if (online) {
        widget.onRetry?.call();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.requiresInternet) {
      return widget.child;
    }

    final networkState = ref.watch(networkStatusProvider);
    if (networkState.isOnline) {
      return widget.child;
    }

    final l10n = S.of(context);
    final message = widget.offlineMessage ?? l10n.authErrorNetworkFailed;

    if (!widget.hasCachedData) {
      return ErrorView(
        title: l10n.somethingWentWrong,
        errorMessage: message,
        onRetry: networkState.isChecking ? null : _handleRetry,
      );
    }

    final theme = Theme.of(context);
    final warningColor = context.appColors.warning;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: SoftCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            borderRadius: AppRadius.lg,
            accentColor: warningColor,
            child: Row(
              children: [
                Icon(
                  Icons.wifi_off_rounded,
                  size: 20,
                  color: warningColor,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                NeumorphicButton(
                  text: l10n.retry,
                  isPrimary: false,
                  isLoading: networkState.isChecking,
                  accentColor: warningColor,
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  textStyle: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  onPressed: networkState.isChecking ? null : _handleRetry,
                ),
              ],
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}
