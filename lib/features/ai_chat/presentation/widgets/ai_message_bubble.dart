import 'package:material_ui/material_ui.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as m;
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/utils/click_throttler.dart';
import 'package:habit_tracker/features/ai_chat/domain/entities/ai_action_entity.dart';
import 'package:habit_tracker/features/ai_chat/domain/entities/chat_message_entity.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:url_launcher/url_launcher.dart';
import 'ai_action_card.dart';
import 'ai_avatar.dart';

/// Neumorphic styled message bubble supporting user and AI responses with
/// molded 3D dual shadows, soft convex gradients, and tactile feedback.
class AiMessageBubble extends StatelessWidget {
  final ChatMessageEntity message;
  final bool isLast;
  final VoidCallback onRetry;
  final Function(AiActionEntity action)? onUndoAction;
  final Function(AiActionEntity action)? onRetryAction;
  final VoidCallback? onViewInHome;

  const AiMessageBubble({
    super.key,
    required this.message,
    required this.isLast,
    required this.onRetry,
    this.onUndoAction,
    this.onRetryAction,
    this.onViewInHome,
  });

  void _copyToClipboard(BuildContext context, String text) {
    if (text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.lightImpact();

    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: Colors.greenAccent,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(isArabic ? 'تم نسخ الرسالة' : 'Message copied to clipboard'),
          ],
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Theme.of(
          context,
        ).colorScheme.inverseSurface.withValues(alpha: 0.9),
      ),
    );
  }

  bool _isMessageRtl(String text, BuildContext context) {
    final hasArabic =
        RegExp(r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]').hasMatch(text);
    if (hasArabic) return true;
    final hasLatin = RegExp(r'[a-zA-Z]').hasMatch(text);
    if (hasLatin) return false;
    return Localizations.localeOf(context).languageCode == 'ar';
  }

  Widget _buildMessageContent(
    BuildContext context,
    ThemeData theme,
    bool isUser,
    bool isDark,
    Color primary,
  ) {
    if (message.text.isEmpty) return const SizedBox.shrink();

    final isRtl = _isMessageRtl(message.text, context);
    final textDirection = isRtl ? TextDirection.rtl : TextDirection.ltr;

    final markdownStyle =
        MarkdownStyleSheet.fromTheme(m.Theme.of(context)).copyWith(
      p: TextStyle(
        fontSize: 14.5,
        fontWeight: isUser ? FontWeight.w500 : FontWeight.w400,
        height: 1.7,
        letterSpacing: 0.0,
        color: isUser
            ? theme.colorScheme.onPrimary
            : theme.colorScheme.onSurface,
      ),
      strong: TextStyle(
        fontSize: 14.8,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.0,
        color: isUser
            ? theme.colorScheme.onPrimary
            : (isDark ? Colors.white : Colors.black87),
      ),
      em: TextStyle(
        fontSize: 14.2,
        fontStyle: FontStyle.italic,
        height: 1.65,
        color: isUser
            ? theme.colorScheme.onPrimary.withValues(alpha: 0.92)
            : theme.colorScheme.onSurface.withValues(alpha: 0.88),
      ),
      h1: TextStyle(
        fontSize: 19.5,
        fontWeight: FontWeight.w800,
        height: 1.4,
        color: isUser ? theme.colorScheme.onPrimary : primary,
      ),
      h1Padding: const EdgeInsets.only(top: 6, bottom: 4),
      h2: TextStyle(
        fontSize: 17.0,
        fontWeight: FontWeight.w700,
        height: 1.45,
        color: isUser ? theme.colorScheme.onPrimary : primary,
      ),
      h2Padding: const EdgeInsets.only(top: 6, bottom: 3),
      h3: TextStyle(
        fontSize: 15.5,
        fontWeight: FontWeight.w700,
        height: 1.45,
        color: isUser
            ? theme.colorScheme.onPrimary
            : (isDark ? Colors.white : Colors.black87),
      ),
      h3Padding: const EdgeInsets.only(top: 4, bottom: 2),
      h4: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        height: 1.5,
        color: isUser
            ? theme.colorScheme.onPrimary
            : theme.colorScheme.onSurface,
      ),
      h5: TextStyle(
        fontSize: 13.0,
        fontWeight: FontWeight.w500,
        height: 1.5,
        color: isUser
            ? theme.colorScheme.onPrimary.withValues(alpha: 0.85)
            : theme.colorScheme.onSurface.withValues(alpha: 0.78),
      ),
      h6: TextStyle(
        fontSize: 11.8,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: isUser
            ? theme.colorScheme.onPrimary.withValues(alpha: 0.78)
            : theme.colorScheme.onSurface.withValues(alpha: 0.65),
      ),
      h6Padding: const EdgeInsets.only(top: 4, bottom: 2),
      blockSpacing: 11.0,
      listBullet: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.bold,
        color: isUser ? theme.colorScheme.onPrimary : primary,
      ),
      listBulletPadding: isRtl
          ? const EdgeInsets.only(left: 6)
          : const EdgeInsets.only(right: 6),
      listIndent: 20.0,
      tableHead: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: isUser ? theme.colorScheme.onPrimary : primary,
      ),
      tableBody: TextStyle(
        fontSize: 12.0,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: isUser
            ? theme.colorScheme.onPrimary
            : theme.colorScheme.onSurface,
      ),
      tablePadding: const EdgeInsets.symmetric(vertical: 4),
      tableBorder: TableBorder.all(
        color: isDark
            ? Colors.white.withValues(alpha: 0.16)
            : Colors.black.withValues(alpha: 0.12),
        width: 1.0,
        borderRadius: BorderRadius.circular(10),
      ),
      tableHeadAlign: TextAlign.center,
      tableCellsPadding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      tableCellsDecoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.black.withValues(alpha: 0.02),
      ),
      blockquote: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        height: 1.6,
        color: isUser
            ? theme.colorScheme.onPrimary
            : theme.colorScheme.onSurface.withValues(alpha: 0.9),
      ),
      blockquotePadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      blockquoteDecoration: BoxDecoration(
        color: isUser
            ? Colors.white.withValues(alpha: 0.12)
            : primary.withValues(alpha: isDark ? 0.10 : 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border(
          right: isRtl
              ? BorderSide(
                  color: isUser ? Colors.white70 : primary,
                  width: 3.5,
                )
              : BorderSide.none,
          left: !isRtl
              ? BorderSide(
                  color: isUser ? Colors.white70 : primary,
                  width: 3.5,
                )
              : BorderSide.none,
        ),
      ),
      code: TextStyle(
        fontSize: 13.8,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.0,
        color: isUser
            ? theme.colorScheme.onPrimary
            : primary,
      ),
      codeblockPadding: const EdgeInsets.all(12),
      codeblockDecoration: BoxDecoration(
        color: isDark ? Colors.black38 : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.black12,
        ),
      ),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            width: 1.0,
            color: isUser
                ? Colors.white.withValues(alpha: 0.25)
                : (isDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : Colors.black.withValues(alpha: 0.10)),
          ),
        ),
      ),
    );

    return Directionality(
      textDirection: textDirection,
      child: MarkdownBody(
        data: message.text,
        selectable: false,
        onTapLink: (text, href, title) {
          if (href != null) {
            launchUrl(Uri.parse(href), mode: LaunchMode.externalApplication);
          }
        },
        styleSheet: markdownStyle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isUser = message.isUser;
    final primary = theme.colorScheme.primary;
    final secondary = theme.colorScheme.secondary;
    final scaffoldBg = theme.scaffoldBackgroundColor;
    final hasText = message.text.isNotEmpty;
    final hasActions = message.actions.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (isUser && message.hasError) ...[
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: _NeumorphicRetryButton(
                onPressed: onRetry,
                tooltip: S.of(context).retry,
              ),
            ),
          ],
          if (!isUser) ...[
            const AiAvatar(size: 32),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: GestureDetector(
              onLongPress: () => _copyToClipboard(context, message.text),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: isUser
                      ? MediaQuery.of(context).size.width * 0.78
                      : MediaQuery.of(context).size.width * 0.88,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: isUser
                      ? LinearGradient(
                          colors: [
                            Color.alphaBlend(
                              Colors.white.withValues(alpha: 0.02),
                              primary,
                            ),
                            primary,
                            Color.alphaBlend(
                              Colors.black.withValues(alpha: 0.02),
                              secondary,
                            ),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : LinearGradient(
                          colors: isDark
                              ? [
                                  Color.alphaBlend(
                                    Colors.white.withValues(alpha: 0.06),
                                    scaffoldBg,
                                  ),
                                  Color.alphaBlend(
                                    Colors.black.withValues(alpha: 0.18),
                                    scaffoldBg,
                                  ),
                                ]
                              : [
                                  Colors.white,
                                  Color.alphaBlend(
                                    const Color(0xFFA3B1C6).withValues(
                                      alpha: 0.12,
                                    ),
                                    scaffoldBg,
                                  ),
                                ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                  borderRadius: BorderRadiusDirectional.only(
                    topStart: const Radius.circular(20),
                    topEnd: const Radius.circular(20),
                    bottomStart: isUser
                        ? const Radius.circular(20)
                        : const Radius.circular(5),
                    bottomEnd: isUser
                        ? const Radius.circular(5)
                        : const Radius.circular(20),
                  ),
                  border: Border.all(
                    color: isUser
                        ? Colors.white.withValues(alpha: 0.28)
                        : (isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : Colors.white.withValues(alpha: 0.85)),
                    width: 1.0,
                  ),
                  boxShadow: AppShadows.softCard(isDark: isDark),
                ),
                child: Column(
                  crossAxisAlignment: isUser
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isUser) ...[
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            size: 11.5,
                            color: primary.withValues(alpha: 0.85),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            S.current.aiCoach,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: primary.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                    ],
                    if (hasText)
                      _buildMessageContent(
                        context,
                        theme,
                        isUser,
                        isDark,
                        primary,
                      ),
                    if (hasActions) ...[
                      if (hasText) const SizedBox(height: 8),
                      for (int i = 0; i < message.actions.length; i++) ...[
                        if (i > 0) const SizedBox(height: 6),
                        AiActionCard(
                          key: ValueKey(message.actions[i].id),
                          action: message.actions[i],
                          onUndo: () => onUndoAction?.call(message.actions[i]),
                          onRetry: () =>
                              onRetryAction?.call(message.actions[i]),
                          onViewInHome: onViewInHome,
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NeumorphicRetryButton extends StatefulWidget {
  final VoidCallback onPressed;
  final String tooltip;

  const _NeumorphicRetryButton({
    required this.onPressed,
    required this.tooltip,
  });

  @override
  State<_NeumorphicRetryButton> createState() => _NeumorphicRetryButtonState();
}

class _NeumorphicRetryButtonState extends State<_NeumorphicRetryButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  final ClickThrottler _tapThrottler = ClickThrottler(
    duration: const Duration(milliseconds: 800),
  );

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      reverseDuration: const Duration(milliseconds: 120),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.88).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void dispose() {
    _tapThrottler.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    await _tapThrottler.runAsync(() async {
      await _controller.forward();
      if (mounted) {
        await _controller.reverse();
      }
      if (mounted) {
        widget.onPressed();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Tooltip(
      message: widget.tooltip,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: GestureDetector(
          onTap: _handleTap,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colorScheme.surface,
              border: Border.all(
                color: theme.colorScheme.error.withValues(alpha: 0.3),
                width: 1,
              ),
              boxShadow: AppShadows.badge(isDark: isDark),
            ),
            child: Icon(
              Icons.refresh_rounded,
              size: 18,
              color: theme.colorScheme.error,
            ),
          ),
        ),
      ),
    );
  }
}
