import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/contracts/habit_facade_contract.dart';
import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/core/error/network_error_handler.dart';
import 'package:habit_tracker/core/providers/core_providers.dart';
import 'package:habit_tracker/core/providers/network_status_provider.dart';
import 'package:habit_tracker/core/services/gemini_service.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import 'package:habit_tracker/features/ai_chat/domain/entities/ai_action_entity.dart';
import 'package:habit_tracker/features/ai_chat/domain/entities/chat_message_entity.dart';
import 'package:habit_tracker/features/ai_chat/domain/repositories/ai_chat_repository.dart';
import 'package:habit_tracker/features/ai_chat/domain/services/ai_system_prompt_builder.dart';
import 'package:habit_tracker/features/ai_chat/domain/services/chat_context_optimizer.dart';
import 'package:habit_tracker/features/ai_chat/domain/usecases/clear_chat_history_usecase.dart';
import 'package:habit_tracker/features/ai_chat/domain/usecases/get_chat_history_usecase.dart';
import 'package:habit_tracker/features/ai_chat/domain/usecases/save_chat_history_usecase.dart';
import 'package:habit_tracker/features/setting/presentation/providers/lang_providers.dart';
import 'package:habit_tracker/generated/l10n.dart';

import 'ai_chat_di_providers.dart';
import 'ai_chat_state.dart';
import 'ai_chat_tool_executor.dart';

export 'ai_chat_di_providers.dart';
export 'ai_chat_state.dart';
export 'ai_chat_tool_executor.dart';

// AsyncNotifier with proper cancellation and Either mapping
class AiChatNotifier extends AsyncNotifier<AiChatState> {
  StreamSubscription<dynamic>? _activeStreamSubscription;
  bool _isDisposed = false;
  bool _isSending = false;
  int? _activeTargetIndex;
  String? _lastContextSignature;
  late AiChatToolExecutor _toolExecutor;

  AiChatRepository get _chatRepository => ref.read(aiChatRepositoryProvider);
  GetChatHistoryUseCase get _getChatHistoryUseCase =>
      ref.read(getChatHistoryUseCaseProvider);
  SaveChatHistoryUseCase get _saveChatHistoryUseCase =>
      ref.read(saveChatHistoryUseCaseProvider);
  ClearChatHistoryUseCase get _clearChatHistoryUseCase =>
      ref.read(clearChatHistoryUseCaseProvider);

  void _recordAction(AiActionEntity action) {
    final current = state.value;
    if (current == null) return;
    final target = _activeTargetIndex;
    if (target != null && target < current.messages.length) {
      final updatedMessages = List<ChatMessageEntity>.from(current.messages);
      final targetMsg = updatedMessages[target];
      final existingIndex = targetMsg.actions.indexWhere(
        (a) => a.id == action.id,
      );
      List<AiActionEntity> newActions;
      if (existingIndex >= 0) {
        newActions = List<AiActionEntity>.from(targetMsg.actions);
        newActions[existingIndex] = action;
      } else {
        newActions = [...targetMsg.actions, action];
      }
      updatedMessages[target] = targetMsg.copyWith(actions: newActions);
      state = AsyncValue.data(current.copyWith(messages: updatedMessages));
    }
  }

  @override
  FutureOr<AiChatState> build() async {
    _isDisposed = false;
    _toolExecutor = AiChatToolExecutor(
      ref: ref,
      chatRepository: _chatRepository,
      getHabitContextSafe: _getHabitContextSafe,
      recordAction: _recordAction,
    );
    ref.onDispose(() {
      _isDisposed = true;
      _cancelActiveStream();
    });

    return _initialize();
  }

  void _cancelActiveStream() {
    _activeStreamSubscription?.cancel();
    _activeStreamSubscription = null;
  }

  Future<HabitContextDto?> _getHabitContextSafe() async {
    try {
      return await ref.read(habitFacadeProvider).getHabitContext();
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to load habit context for AI chat session',
        tag: 'AiChatNotifier',
        error: e,
        stackTrace: stack,
      );
      return null;
    }
  }

  Future<AiChatState> _initialize() async {
    final habitContext = await _getHabitContextSafe();
    final result = await _getChatHistoryUseCase();

    return result.fold(
      (failure) async {
        AppLogger.warning(
          'Failed to load chat history: ${failure.toMessage()}',
          tag: 'AiChatNotifier',
        );
        await _initSession(habitContext, const []);
        return AiChatState(activeFailure: failure);
      },
      (entities) async {
        await _initSession(habitContext, entities);
        if (entities.isEmpty) {
          Future.microtask(() => _generateInitialGreeting());
        }
        return AiChatState(messages: entities);
      },
    );
  }

  String _computeContextSignature(
    HabitContextDto? habitContext,
    bool isArabic,
  ) {
    final habitsPart = (habitContext?.habits ?? const [])
        .map((h) => '${h.id}:${h.name.trim()}:${h.isCompleted}')
        .join('|');
    return '$isArabic|${habitContext?.streak ?? 0}|$habitsPart';
  }

  Future<void> _initSession(
    HabitContextDto? habitContext,
    List<ChatMessageEntity> history,
  ) async {
    // 1. Fetch persistent long-term memories
    final memoriesResult = await _chatRepository.getUserMemories();
    final memories = memoriesResult.getOrElse(() => []);

    // 2. Fetch session cumulative summary
    final summaryResult = await _chatRepository.getSessionSummary();
    final summary = summaryResult.getOrElse(() => null);

    // 3. Optimize conversation history via sliding window & token pruning
    final optimized = ChatContextOptimizer.optimize(
      fullHistory: history,
      existingSummary: summary,
    );

    // 4. Trigger asynchronous background summarization for older messages
    if (optimized.needsSummarization &&
        optimized.messagesToSummarize.isNotEmpty) {
      _summarizeOlderMessagesInBackground(
        optimized.messagesToSummarize,
        summary,
      );
    }

    // 5. Construct enriched system instruction with long-term memory & past summary
    final isArabic = ref.read(langNotifierProvider).isArabic;
    _lastContextSignature = _computeContextSignature(habitContext, isArabic);
    final basePrompt = AiSystemPromptBuilder.build(
      habitContext: habitContext,
      isArabic: isArabic,
    );
    final enrichedPrompt = ChatContextOptimizer.enrichSystemPrompt(
      baseSystemPrompt: basePrompt,
      conversationSummary: optimized.activeSummary,
      userMemories: memories,
      isArabic: isArabic,
    );

    _chatRepository.initChatSession(
      systemInstruction: enrichedPrompt,
      history: optimized.windowMessages,
      toolHandler: _toolExecutor.handleToolCall,
    );
  }

  void _summarizeOlderMessagesInBackground(
    List<ChatMessageEntity> messages,
    String? currentSummary,
  ) {
    Future.microtask(() async {
      try {
        final buffer = StringBuffer();
        if (currentSummary != null && currentSummary.trim().isNotEmpty) {
          buffer.writeln('Previous Context:\n$currentSummary\n');
        }
        for (final m in messages) {
          buffer.writeln('${m.isUser ? "User" : "Coach"}: ${m.text}');
        }

        final newSummary = await ref
            .read(geminiServiceProvider)
            .summarizeConversation(buffer.toString());
        if (newSummary != null && newSummary.trim().isNotEmpty) {
          await _chatRepository.updateSessionSummary(newSummary);
        }
      } catch (e, stack) {
        AppLogger.warning(
          'Background conversation summary update failed',
          tag: 'AiChatNotifier',
          error: e,
          stackTrace: stack,
        );
      }
    });
  }

  Future<void> undoAction(AiActionEntity action) async {
    if (action.status == AiActionStatus.undone ||
        action.status == AiActionStatus.failed) {
      return;
    }
    final isArabic = ref.read(langNotifierProvider).isArabic;

    try {
      await _toolExecutor.executeUndo(action);

      final current = state.value;
      if (current != null) {
        final updatedMessages = current.messages.map((msg) {
          if (!msg.actions.any((a) => a.id == action.id)) return msg;
          final updatedActions = msg.actions.map((a) {
            if (a.id == action.id) {
              return a.copyWith(status: AiActionStatus.undone);
            }
            return a;
          }).toList();
          return msg.copyWith(actions: updatedActions);
        }).toList();

        state = AsyncValue.data(current.copyWith(messages: updatedMessages));
        await _saveHistory();
      }
    } catch (e, stack) {
      AppLogger.warning(
        'Error undoing action: $e',
        tag: 'AiChatNotifier',
        error: e,
        stackTrace: stack,
      );
      state = AsyncValue.data(
        (state.value ?? const AiChatState()).copyWith(
          activeFailure: ServerFailure(
            isArabic
                ? 'فشل التراجع عن الإجراء: ${e.toString()}'
                : 'Failed to undo action: ${e.toString()}',
          ),
        ),
      );
    }
  }

  /// Retries executing an action that previously failed
  Future<void> retryAction(AiActionEntity action) async {
    final isArabic = ref.read(langNotifierProvider).isArabic;

    try {
      final result = await _toolExecutor.executeRetry(action);
      final current = state.value;
      if (current != null) {
        final updatedMessages = current.messages.map((msg) {
          if (!msg.actions.any((a) => a.id == action.id)) return msg;
          final updatedActions = msg.actions.map((a) {
            if (a.id == action.id) {
              if (result.success) {
                final payload = Map<String, dynamic>.from(result.newPayload)
                  ..remove('error');
                return a.copyWith(
                  status: AiActionStatus.completed,
                  title: result.newTitle ?? a.title,
                  payload: payload,
                );
              }
              return a.copyWith(
                status: AiActionStatus.failed,
                payload: {
                  ...result.newPayload,
                  'error': isArabic
                      ? 'فشلت إعادة المحاولة'
                      : 'Retry attempt failed',
                },
              );
            }
            return a;
          }).toList();
          return msg.copyWith(actions: updatedActions);
        }).toList();

        state = AsyncValue.data(current.copyWith(messages: updatedMessages));
        await _saveHistory();
        if (result.success) {
          HapticFeedback.mediumImpact();
        }
      }
    } catch (e, stack) {
      AppLogger.warning(
        'Error retrying action: $e',
        tag: 'AiChatNotifier',
        error: e,
        stackTrace: stack,
      );
    }
  }

  Future<void> _generateInitialGreeting() async {
    if (_isDisposed) return;
    const greetingPlaceholder = ChatMessageEntity(
      text: '',
      isUser: false,
    );
    final currentState = state.value ?? const AiChatState();
    final updated = [...currentState.messages, greetingPlaceholder];

    state = AsyncValue.data(currentState.copyWith(messages: updated));

    await _sendChatMessageWithRetry(
      text: S.current.initialGreeting,
      targetIndex: updated.length - 1,
      isGreeting: true,
    );

    if (_isDisposed) return;

    final latestMessages = state.value?.messages ?? [];
    if (latestMessages.isNotEmpty && latestMessages.last.hasError) {
      state = AsyncValue.data(
        (state.value ?? currentState).copyWith(
          messages: latestMessages.sublist(0, latestMessages.length - 1),
        ),
      );
    }
  }

  Future<void> _finalizeFailedTargetMessage(
    int targetIndex,
    AiChatState fallbackState,
  ) async {
    if (_isDisposed) return;
    final currentMessages = state.value?.messages ?? [];
    if (currentMessages.length > targetIndex &&
        currentMessages[targetIndex].hasError) {
      final targetMsg = currentMessages[targetIndex];
      final list = List<ChatMessageEntity>.from(currentMessages);
      if (targetMsg.actions.isEmpty && targetMsg.text.isEmpty) {
        list.removeAt(targetIndex);
        final userIndex = targetIndex - 1;
        if (userIndex >= 0 && userIndex < list.length) {
          list[userIndex] = list[userIndex].copyWith(hasError: true);
        }
      } else {
        // Retain the message if it has actions or partial text so actions never disappear
        list[targetIndex] = targetMsg.copyWith(hasError: false);
      }
      state = AsyncValue.data(
        (state.value ?? fallbackState).copyWith(
          messages: list,
          isStreaming: false,
          statusMessage: '',
        ),
      );
      await _saveHistory();
    }
  }

  Future<void> _handleUnexpectedSendError(
    Object error,
    StackTrace stackTrace,
    int targetIndex,
    AiChatState fallbackState,
  ) async {
    final failure = NetworkErrorHandler.handle(error, stackTrace);
    _lastContextSignature = null;
    if (_isDisposed) return;

    final current = state.value ?? fallbackState;
    final list = List<ChatMessageEntity>.from(current.messages);
    if (targetIndex >= 0 && targetIndex < list.length) {
      final targetMsg = list[targetIndex];
      if (!targetMsg.isUser &&
          targetMsg.actions.isEmpty &&
          targetMsg.text.isEmpty) {
        list.removeAt(targetIndex);
        final userIndex = targetIndex - 1;
        if (userIndex >= 0 && userIndex < list.length) {
          list[userIndex] = list[userIndex].copyWith(hasError: true);
        }
      } else {
        list[targetIndex] = targetMsg.copyWith(hasError: true);
      }
    }

    state = AsyncValue.data(
      current.copyWith(
        messages: list,
        isStreaming: false,
        statusMessage: '',
        activeFailure: failure,
      ),
    );
    await _saveHistory();
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final currentState = state.value ?? const AiChatState();
    if (_isDisposed || _isSending || currentState.isStreaming) return;

    _isSending = true;
    final userMessage = ChatMessageEntity(
      text: trimmed,
      isUser: true,
      timestamp: DateTime.now(),
    );
    const responsePlaceholder = ChatMessageEntity(
      text: '',
      isUser: false,
    );

    final updatedMessages = [
      ...currentState.messages,
      userMessage,
      responsePlaceholder,
    ];
    final targetIndex = updatedMessages.length - 1;

    state = AsyncValue.data(
      currentState.copyWith(
        messages: updatedMessages,
        isStreaming: true,
        statusMessage: '',
        clearFailure: true,
      ),
    );

    try {
      // Refresh session system instruction if habits, completion states, or language changed
      final freshContext = await _getHabitContextSafe();
      if (_isDisposed) return;

      final isArabic = ref.read(langNotifierProvider).isArabic;
      final currentSig = _computeContextSignature(freshContext, isArabic);
      if (_lastContextSignature != currentSig) {
        await _initSession(freshContext, currentState.messages);
        if (_isDisposed) return;
      }

      await _sendChatMessageWithRetry(
        text: trimmed,
        targetIndex: targetIndex,
      );

      if (_isDisposed) return;
      await _finalizeFailedTargetMessage(targetIndex, currentState);
    } catch (e, stack) {
      await _handleUnexpectedSendError(e, stack, targetIndex, currentState);
    } finally {
      _isSending = false;
      if (!_isDisposed && (state.value?.isStreaming ?? false)) {
        final latest = state.value ?? currentState;
        state = AsyncValue.data(
          latest.copyWith(isStreaming: false, statusMessage: ''),
        );
      }
    }
  }

  Future<void> retryMessage(ChatMessageEntity userMessage) async {
    final currentState = state.value;
    if (currentState == null ||
        _isDisposed ||
        _isSending ||
        currentState.isStreaming) {
      return;
    }

    final index = currentState.messages.indexOf(userMessage);
    if (index == -1) return;

    _isSending = true;
    final pruned = currentState.messages.sublist(0, index + 1);
    pruned[index] = pruned[index].copyWith(hasError: false);

    const responsePlaceholder = ChatMessageEntity(
      text: '',
      isUser: false,
    );
    final nextList = [...pruned, responsePlaceholder];
    final targetIndex = nextList.length - 1;

    state = AsyncValue.data(
      currentState.copyWith(
        messages: nextList,
        isStreaming: true,
        statusMessage: '',
        clearFailure: true,
      ),
    );

    try {
      final List<ChatMessageEntity> historyEntities = [];
      for (int i = 0; i < index; i++) {
        final msg = nextList[i];
        if (!msg.hasError) {
          historyEntities.add(msg);
        }
      }

      final habitContext = await _getHabitContextSafe();
      if (_isDisposed) return;

      await _initSession(habitContext, historyEntities);
      if (_isDisposed) return;

      await _sendChatMessageWithRetry(
        text: userMessage.text,
        targetIndex: targetIndex,
      );

      if (_isDisposed) return;
      await _finalizeFailedTargetMessage(targetIndex, currentState);
    } catch (e, stack) {
      await _handleUnexpectedSendError(e, stack, targetIndex, currentState);
    } finally {
      _isSending = false;
      if (!_isDisposed && (state.value?.isStreaming ?? false)) {
        final latest = state.value ?? currentState;
        state = AsyncValue.data(
          latest.copyWith(isStreaming: false, statusMessage: ''),
        );
      }
    }
  }

  Future<void> _sendChatMessageWithRetry({
    required String text,
    required int targetIndex,
    bool isGreeting = false,
  }) async {
    _activeTargetIndex = targetIndex;
    try {
      const int maxAttempts = 3;
      int attempt = 0;

      while (attempt < maxAttempts) {
        if (_isDisposed) return;
        attempt++;

        final current = state.value ?? const AiChatState();
        state = AsyncValue.data(
          current.copyWith(
            isStreaming: true,
            statusMessage: '',
            clearFailure: true,
          ),
        );

        Failure? encounteredFailure;
        String accumulatedText = '';
        final completer = Completer<void>();

        _cancelActiveStream();

        final stream = _chatRepository.sendMessageStream(text);
        _activeStreamSubscription = stream.listen(
          (either) {
            if (_isDisposed) return;
            either.fold(
              (failure) {
                encounteredFailure = failure;
                _cancelActiveStream();
                if (!completer.isCompleted) completer.complete();
              },
              (chunk) {
                if (chunk.isNotEmpty) {
                  accumulatedText += chunk;
                  final latest = state.value ?? current;
                  if (targetIndex < latest.messages.length) {
                    final updated = List<ChatMessageEntity>.from(
                      latest.messages,
                    );
                    updated[targetIndex] = updated[targetIndex].copyWith(
                      text: accumulatedText,
                      hasError: false,
                    );
                    state = AsyncValue.data(
                      latest.copyWith(messages: updated, isStreaming: true),
                    );
                  }
                }
              },
            );
          },
          onError: (err, stack) {
            encounteredFailure = NetworkErrorHandler.handle(err, stack);
            if (!completer.isCompleted) completer.complete();
          },
          onDone: () {
            if (!completer.isCompleted) completer.complete();
          },
          cancelOnError: true,
        );

        await completer.future;

        if (_isDisposed) {
          _cancelActiveStream();
          return;
        }

        if (encounteredFailure == null) {
          final latestState = state.value ?? current;
          final finalTrimmed = accumulatedText.trim();
          if (targetIndex < latestState.messages.length &&
              finalTrimmed != latestState.messages[targetIndex].text) {
            final finalized = List<ChatMessageEntity>.from(
              latestState.messages,
            );
            finalized[targetIndex] = finalized[targetIndex].copyWith(
              text: finalTrimmed,
              hasError: false,
            );
            state = AsyncValue.data(
              latestState.copyWith(
                messages: finalized,
                isStreaming: false,
                statusMessage: '',
              ),
            );
          } else {
            state = AsyncValue.data(
              latestState.copyWith(
                isStreaming: false,
                statusMessage: '',
              ),
            );
          }
          await _saveHistory();
          return;
        }

        final failure = encounteredFailure!;
        _lastContextSignature = null;
        if (failure is NetworkFailure || failure is TimeoutFailure) {
          unawaited(ref.read(networkStatusProvider.notifier).checkConnection());
        }

        final failureMsg = failure.toMessage().toLowerCase();
        final isModelError =
            failureMsg.contains('model') ||
            failureMsg.contains('not found') ||
            failureMsg.contains('deprecated');
        final isRateLimit =
            failureMsg.contains('quota') ||
            failureMsg.contains('rate limit') ||
            failureMsg.contains('429');
        final isBusy =
            failureMsg.contains('503') ||
            failureMsg.contains('busy') ||
            failureMsg.contains('demand');

        if (isModelError && attempt < maxAttempts) {
          final isArabic = ref.read(langNotifierProvider).isArabic;
          state = AsyncValue.data(
            (state.value ?? current).copyWith(
              statusMessage: isArabic
                  ? 'جاري الاتصال بنموذج ذكاء اصطناعي بديل...'
                  : 'Connecting to alternative AI model...',
            ),
          );
          final switched = await GeminiService.trySwitchToWorkingModel();
          if (_isDisposed) return;
          if (switched != null) {
            final habitContext = await _getHabitContextSafe();
            if (_isDisposed) return;
            await _initSession(habitContext, state.value?.messages ?? []);
            if (_isDisposed) return;
            continue;
          }
        }

        if ((isRateLimit || isBusy) && attempt < maxAttempts) {
          final double retrySeconds = 3.0 * attempt;
          for (int sec = retrySeconds.ceil(); sec > 0; sec--) {
            if (_isDisposed) return;
            final isArabic = ref.read(langNotifierProvider).isArabic;
            state = AsyncValue.data(
              (state.value ?? current).copyWith(
                statusMessage: isArabic
                    ? (isRateLimit
                          ? 'تم تجاوز حد الطلبات. جاري إعادة المحاولة خلال $sec ثانية...'
                          : 'الخدمة مشغولة مؤقتاً. جاري إعادة المحاولة خلال $sec ثانية...')
                    : (isRateLimit
                          ? 'Rate limit exceeded. Retrying in $sec seconds...'
                          : 'Service temporarily busy. Retrying in $sec seconds...'),
              ),
            );
            await Future.delayed(const Duration(seconds: 1));
          }
          continue;
        }

        final latest = state.value ?? current;
        if (targetIndex < latest.messages.length) {
          final updated = List<ChatMessageEntity>.from(latest.messages);
          updated[targetIndex] = updated[targetIndex].copyWith(hasError: true);
          state = AsyncValue.data(
            latest.copyWith(
              messages: updated,
              isStreaming: false,
              statusMessage: '',
              activeFailure: isGreeting ? null : failure,
            ),
          );
        }
        break;
      }

      if (!_isDisposed) {
        final latest = state.value ?? const AiChatState();
        state = AsyncValue.data(
          latest.copyWith(isStreaming: false, statusMessage: ''),
        );
      }
    } finally {
      _activeTargetIndex = null;
    }
  }

  Future<void> _saveHistory() async {
    final messages = state.value?.messages ?? [];
    final saveResult = await _saveChatHistoryUseCase(messages);
    saveResult.fold(
      (failure) => AppLogger.warning(
        'Failed to save history: ${failure.toMessage()}',
        tag: 'AiChatNotifier',
      ),
      (_) => null,
    );
  }

  Future<void> clearChat() async {
    _cancelActiveStream();
    final currentState = state.value ?? const AiChatState();
    state = AsyncValue.data(currentState.copyWith(messages: const []));

    final clearResult = await _clearChatHistoryUseCase();
    clearResult.fold(
      (failure) => AppLogger.warning(
        'Failed to clear history: ${failure.toMessage()}',
        tag: 'AiChatNotifier',
      ),
      (_) => null,
    );

    final habitContext = await _getHabitContextSafe();
    await _initSession(habitContext, const []);
    _generateInitialGreeting();
  }
}

final aiChatNotifierProvider =
    AsyncNotifierProvider<AiChatNotifier, AiChatState>(
      AiChatNotifier.new,
    );
