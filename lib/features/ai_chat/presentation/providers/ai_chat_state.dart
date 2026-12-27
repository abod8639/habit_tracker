import 'package:habit_tracker/core/error/failures.dart';
import 'package:habit_tracker/features/ai_chat/domain/entities/chat_message_entity.dart';

class AiChatState {
  final List<ChatMessageEntity> messages;
  final bool isStreaming;
  final String statusMessage;
  final Failure? activeFailure;

  const AiChatState({
    this.messages = const [],
    this.isStreaming = false,
    this.statusMessage = '',
    this.activeFailure,
  });

  AiChatState copyWith({
    List<ChatMessageEntity>? messages,
    bool? isStreaming,
    String? statusMessage,
    Failure? activeFailure,
    bool clearFailure = false,
  }) {
    return AiChatState(
      messages: messages ?? this.messages,
      isStreaming: isStreaming ?? this.isStreaming,
      statusMessage: statusMessage ?? this.statusMessage,
      activeFailure: clearFailure
          ? null
          : (activeFailure ?? this.activeFailure),
    );
  }
}
