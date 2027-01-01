import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/routes/app_router.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/core/theme/app_colors.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_extensions.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/core/utils/click_throttler.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../providers/profile_providers.dart';
import 'profile_ui_helpers.dart';

/// Attaches a reactive listener that surfaces a floating Neumorphic alert banner
/// for incoming friend requests (interactive Accept + View) and 1v1 duel events
/// (view-only, tap to open the duels section directly).
abstract final class SocialAlertHelper {
  static OverlayEntry? _activeOverlay;

  static void attach(WidgetRef ref, BuildContext context) {
    ref.listen<SocialAlertEvent?>(
      profileNotifierProvider.select((s) => s.value?.pendingSocialAlert),
      (previous, next) {
        if (next == null || !context.mounted) return;
        ref.read(profileNotifierProvider.notifier).clearPendingSocialAlert();
        _showAlert(ref: ref, context: context, event: next);
      },
    );
  }

  static void _showAlert({
    required WidgetRef ref,
    required BuildContext context,
    required SocialAlertEvent event,
  }) {
    final overlay =
        AppRouter.navigatorKey.currentState?.overlay ??
        Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    _dismissActive();

    final l10n = S.of(context);
    final appColors = context.appColors;

    final ({String title, String subtitle, Color accent, String? svgAsset})
    meta = switch (event.kind) {
      SocialAlertKind.friendRequestIncoming => (
        title: l10n.friendRequestNotifTitle,
        subtitle: l10n.friendRequestNotifBody(event.peerName),
        accent: appColors.success,
        svgAsset: null,
      ),
      SocialAlertKind.duelInviteIncoming => (
        title: l10n.duelInviteNotifTitle,
        subtitle: l10n.duelInviteNotifBody(event.peerName),
        accent: AppColors.duelPink,
        svgAsset: ProfileUiHelpers.lightningSvg,
      ),
      SocialAlertKind.duelAccepted => (
        title: l10n.duelAcceptedNotifTitle,
        subtitle: l10n.duelAcceptedNotifBody(event.peerName),
        accent: appColors.success,
        svgAsset: ProfileUiHelpers.lightningSvg,
      ),
      SocialAlertKind.duelDeclined => (
        title: l10n.duelDeclinedNotifTitle,
        subtitle: l10n.duelDeclinedNotifBody(event.peerName),
        accent: appColors.danger,
        svgAsset: ProfileUiHelpers.lightningSvg,
      ),
      SocialAlertKind.duelOvertaken => (
        title: l10n.duelOvertakenNotifTitle(event.peerName),
        subtitle: l10n.duelOvertakenNotifBody(event.xpGap ?? 0),
        accent: appColors.warning,
        svgAsset: ProfileUiHelpers.lightningSvg,
      ),
    };

    void openTarget() {
      try {
        final route = event.isFriendRequest
            ? '${AppRoutes.leaderboard}?tab=rivals&openRequests=1'
            : '${AppRoutes.leaderboard}?scrollTo=duels&duelId=${Uri.encodeQueryComponent(event.entityId)}';
        AppRouter.router.push(route);
      } catch (e, stack) {
        AppLogger.warning(
          'Failed to navigate from social alert banner',
          tag: 'SocialAlertHelper',
          error: e,
          stackTrace: stack,
        );
      }
    }

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _FloatingSocialAlertToast(
        title: meta.title,
        subtitle: meta.subtitle,
        peerName: event.peerName,
        accentColor: meta.accent,
        svgAsset: meta.svgAsset,
        isFriendRequest: event.isFriendRequest,
        acceptLabel: l10n.friendRequestAccept,
        viewLabel: l10n.friendRequestNotifViewAction,
        onTap: () {
          _dismissEntry(entry);
          openTarget();
        },
        onAccept: event.isFriendRequest
            ? () async {
                final ok = await ref
                    .read(profileNotifierProvider.notifier)
                    .respondToFriendRequest(
                      requestId: event.entityId,
                      accept: true,
                    );
                _dismissEntry(entry);
                if (ok && context.mounted) {
                  final messenger = ScaffoldMessenger.maybeOf(context);
                  messenger?.hideCurrentSnackBar();
                  messenger?.showSnackBar(
                    SnackBar(
                      content: Text(l10n.friendRequestAcceptedSuccess),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            : null,
        onDismissed: () => _dismissEntry(entry),
      ),
    );

    _activeOverlay = entry;
    overlay.insert(entry);
  }

  static void _dismissEntry(OverlayEntry entry) {
    if (_activeOverlay == entry) {
      _activeOverlay = null;
    }
    if (entry.mounted) {
      entry.remove();
    }
  }

  static void _dismissActive() {
    final existing = _activeOverlay;
    _activeOverlay = null;
    if (existing != null && existing.mounted) {
      existing.remove();
    }
  }
}

class _FloatingSocialAlertToast extends StatefulWidget {
  final String title;
  final String subtitle;
  final String peerName;
  final Color accentColor;
  final String? svgAsset;
  final bool isFriendRequest;
  final String acceptLabel;
  final String viewLabel;
  final VoidCallback onTap;
  final Future<void> Function()? onAccept;
  final VoidCallback onDismissed;

  const _FloatingSocialAlertToast({
    required this.title,
    required this.subtitle,
    required this.peerName,
    required this.accentColor,
    required this.svgAsset,
    required this.isFriendRequest,
    required this.acceptLabel,
    required this.viewLabel,
    required this.onTap,
    required this.onAccept,
    required this.onDismissed,
  });

  @override
  State<_FloatingSocialAlertToast> createState() =>
      _FloatingSocialAlertToastState();
}

class _FloatingSocialAlertToastState extends State<_FloatingSocialAlertToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  late final Animation<double> _scale;
  final ClickThrottler _tapThrottler = ClickThrottler();
  Timer? _dismissTimer;
  bool _isAccepting = false;
  bool _isDismissing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      reverseDuration: const Duration(milliseconds: 220),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
      reverseCurve: Curves.easeInCubic,
    );
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.35),
      end: Offset.zero,
    ).animate(curved);
    _scale = Tween<double>(begin: 0.94, end: 1.0).animate(curved);

    _controller.forward();
    _dismissTimer = Timer(const Duration(seconds: 6), _dismiss);
  }

  Future<void> _dismiss() async {
    if (!mounted || _isDismissing || _isAccepting) return;
    _isDismissing = true;
    await _controller.reverse();
    if (mounted) {
      widget.onDismissed();
    }
  }

  Future<void> _handleAccept() async {
    final onAccept = widget.onAccept;
    if (onAccept == null || _isAccepting) return;
    _dismissTimer?.cancel();
    setState(() => _isAccepting = true);
    try {
      await onAccept();
    } finally {
      if (mounted) {
        setState(() => _isAccepting = false);
      }
    }
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _tapThrottler.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = context.isDark;
    final topPadding = MediaQuery.paddingOf(context).top;

    return Positioned(
      top: topPadding + 14,
      left: 16,
      right: 16,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: FadeTransition(
            opacity: _opacity,
            child: SlideTransition(
              position: _slide,
              child: ScaleTransition(
                scale: _scale,
                child: Material(
                  color: AppColors.transparent,
                  child: GestureDetector(
                    onTap: () => _tapThrottler.run(widget.onTap),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: AppRadius.cardRadius,
                        gradient: ThemeUtils.softGradient(
                          baseColor: theme.cardColor,
                          isDark: isDark,
                        ),
                        border: Border.all(
                          color: widget.accentColor.withValues(
                            alpha: isDark ? 0.65 : 0.50,
                          ),
                          width: 1.4,
                        ),
                        boxShadow: [
                          ...AppShadows.softCard(isDark: isDark),
                          ...AppShadows.bloom(
                            color: widget.accentColor,
                            isDark: isDark,
                            blur: 14,
                            spread: 0.4,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: widget.accentColor.withValues(
                                    alpha: isDark ? 0.22 : 0.14,
                                  ),
                                  border: Border.all(
                                    color: widget.accentColor.withValues(
                                      alpha: 0.45,
                                    ),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: widget.svgAsset != null
                                    ? Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: SvgPicture.asset(
                                          widget.svgAsset!,
                                        ),
                                      )
                                    : Text(
                                        widget.peerName.isNotEmpty
                                            ? widget.peerName[0].toUpperCase()
                                            : '?',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: widget.accentColor,
                                        ),
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: widget.accentColor,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      widget.subtitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: _dismiss,
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          if (widget.isFriendRequest &&
                              widget.onAccept != null) ...[
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: NeumorphicButton(
                                    text: widget.viewLabel,
                                    height: 36,
                                    isPrimary: false,
                                    onPressed: _isAccepting
                                        ? null
                                        : () =>
                                              _tapThrottler.run(widget.onTap),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: NeumorphicButton(
                                    text: widget.acceptLabel,
                                    height: 36,
                                    accentColor: widget.accentColor,
                                    isLoading: _isAccepting,
                                    onPressed: _isAccepting
                                        ? null
                                        : _handleAccept,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
