import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker/core/components/app_confirmation_dialog.dart';
import 'package:habit_tracker/core/components/network_guard_wrapper.dart';
import 'package:habit_tracker/core/components/page_entrance_transition.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/routes/app_routes.dart';
import 'package:habit_tracker/generated/l10n.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../providers/ai_chat_providers.dart';
import '../widgets/ai_chat_app_bar.dart';
import '../widgets/ai_chat_error_view.dart';
import '../widgets/ai_empty_state.dart';
import '../widgets/ai_message_bubble.dart';
import '../widgets/ai_message_input.dart';
import '../widgets/ai_typing_indicator.dart';

/// Clean Architecture Presentation Page for AI Chat powered by Riverpod AsyncNotifier.
/// Orchestrates the Neumorphic chat components while utilizing AsyncValue.when for robust
/// error boundaries and zero-crash fallback states.
class AiChatPage extends ConsumerStatefulWidget {
  const AiChatPage({super.key});

  @override
  ConsumerState<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends ConsumerState<AiChatPage> {
  late final TextEditingController _textController;
  late final ScrollController _scrollController;
  bool _hasInitialScrolled = false;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _jumpToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
          }
        });
      }
    });
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted && _scrollController.hasClients) {
        final max = _scrollController.position.maxScrollExtent;
        if (_scrollController.offset < max) {
          _scrollController.jumpTo(max);
        }
      }
    });
  }

  void _scrollToBottom({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        final max = _scrollController.position.maxScrollExtent;
        if (animate) {
          _scrollController.animateTo(
            max,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        } else {
          _scrollController.jumpTo(max);
        }
      }
    });
  }

  void _handlePromptSelected(String prompt) {
    _textController.text = prompt;
    _handleSend();
  }

  void _handleSend() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();
    ref.read(aiChatNotifierProvider.notifier).sendMessage(text);
    _scrollToBottom(animate: true);
  }

  Future<void> _confirmClearChat() async {
    final confirmed = await AppConfirmationDialog.show(
      context: context,
      title: S.current.clearChatTitle,
      message: S.current.clearChatConfirm,
      confirmText: S.current.delete,
      cancelText: S.current.cancel,
      isDestructive: true,
      icon: Icons.delete_sweep_rounded,
    );

    if (confirmed == true && mounted) {
      _hasInitialScrolled = false;
      await ref.read(aiChatNotifierProvider.notifier).clearChat();
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncChatState = ref.watch(aiChatNotifierProvider);
    final theme = Theme.of(context);

    // Ensure automatic scroll down to the bottom when entering the chat with previous messages
    asyncChatState.whenData((chatState) {
      if (chatState.messages.isEmpty) {
        _hasInitialScrolled = false;
      } else if (!_hasInitialScrolled) {
        _hasInitialScrolled = true;
        _jumpToBottom();
      }
    });

    // Listen to transient messaging failures and present elegant SnackBars
    ref.listen<Failure?>(
      aiChatNotifierProvider.select((s) => s.value?.activeFailure),
      (prev, nextFailure) {
        if (nextFailure != null && mounted) {
          final errorMessage = nextFailure.toMessage();
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      errorMessage,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ],
              ),
              backgroundColor: theme.colorScheme.error,
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              duration: const Duration(seconds: 4),
            ),
          );
        }
      },
    );

    // Auto-scroll when messages count updates
    ref.listen<int?>(
      aiChatNotifierProvider.select((s) => s.value?.messages.length),
      (prev, next) {
        if (next != null && next != prev) {
          _scrollToBottom(animate: true);
        }
      },
    );

    // Auto-scroll while AI message is streaming so the user automatically follows new text
    ref.listen<String?>(
      aiChatNotifierProvider.select((s) => s.value?.messages.lastOrNull?.text),
      (prev, next) {
        if (next != null && next != prev) {
          if (_scrollController.hasClients) {
            final max = _scrollController.position.maxScrollExtent;
            final current = _scrollController.offset;
            // Only auto-follow if user is already near the bottom (within 250px)
            if (max - current <= 250) {
              _scrollController.jumpTo(max);
            }
          }
        }
      },
    );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AiChatAppBar(
        onClearChat: _confirmClearChat,
      ),
      body: asyncChatState.when(
        loading: () => Center(
          child: CircularProgressIndicator.adaptive(
            valueColor: AlwaysStoppedAnimation<Color>(
              theme.colorScheme.primary,
            ),
          ),
        ),
        error: (error, _) => AiChatErrorView(
          errorMessage: error is Failure ? error.toMessage() : error.toString(),
          onRetry: () => ref.invalidate(aiChatNotifierProvider),
        ),
        data: (chatState) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: NetworkGuardWrapper(
                  hasCachedData: true,
                  onRetry: () {
                    final messages = chatState.messages;
                    final lastFailedUser = messages.lastWhere(
                      (m) => m.isUser && m.hasError,
                      orElse: () => const ChatMessageEntity(
                        text: '',
                        isUser: true,
                      ),
                    );
                    if (lastFailedUser.text.isNotEmpty) {
                      ref
                          .read(aiChatNotifierProvider.notifier)
                          .retryMessage(lastFailedUser);
                    }
                  },
                  child: const SizedBox.shrink(),
                ),
              ),
              // Main Messages View
              Expanded(
                child: chatState.messages.isEmpty
                    ? AiEmptyState(
                        onPromptSelected: _handlePromptSelected,
                      )
                    : PageEntranceTransition(
                        index: 0,
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                          itemCount: chatState.messages.length,
                          itemBuilder: (context, index) {
                            final message = chatState.messages[index];
                            final isLast =
                                index == chatState.messages.length - 1;

                            return AiMessageBubble(
                              message: message,
                              isLast: isLast,
                              onRetry: () => ref
                                  .read(aiChatNotifierProvider.notifier)
                                  .retryMessage(message),
                              onRetryAction: (action) async {
                                await ref
                                    .read(aiChatNotifierProvider.notifier)
                                    .retryAction(action);
                              },
                              onUndoAction: (action) async {
                                await ref
                                    .read(aiChatNotifierProvider.notifier)
                                    .undoAction(action);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Row(
                                        children: [
                                          const Icon(
                                            Icons.undo_rounded,
                                            color: Colors.greenAccent,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            S.of(context).aiActionUndoneSuccess,
                                          ),
                                        ],
                                      ),
                                      duration: const Duration(seconds: 2),
                                      behavior: SnackBarBehavior.floating,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      backgroundColor: Theme.of(context)
                                          .colorScheme
                                          .inverseSurface
                                          .withValues(alpha: 0.9),
                                    ),
                                  );
                                }
                              },
                              onViewInHome: () {
                                if (Navigator.of(context).canPop()) {
                                  Navigator.of(context).pop();
                                } else {
                                  context.go(AppRoutes.home);
                                }
                              },
                            );
                          },
                        ),
                      ),
              ),

              // Streaming / Typing indicator with status message
              if (chatState.isStreaming)
                AiTypingIndicator(
                  loadingMessage: chatState.statusMessage,
                ),

              // Neumorphic Input Dock
              PageEntranceTransition(
                index: 1,
                child: AiMessageInput(
                  textController: _textController,
                  isLoading: chatState.isStreaming,
                  onSend: _handleSend,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
