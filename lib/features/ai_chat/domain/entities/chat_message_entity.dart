import 'ai_action_entity.dart';

/// Pure domain entity representing a chat message in the AI coach conversation.
class ChatMessageEntity {
  final String text;
  final bool isUser;
  final bool hasError;
  final DateTime? timestamp;
  final List<AiActionEntity> actions;

  const ChatMessageEntity({
    required this.text,
    required this.isUser,
    this.hasError = false,
    this.timestamp,
    this.actions = const [],
  });

  ChatMessageEntity copyWith({
    String? text,
    bool? isUser,
    bool? hasError,
    DateTime? timestamp,
    List<AiActionEntity>? actions,
  }) {
    return ChatMessageEntity(
      text: text ?? this.text,
      isUser: isUser ?? this.isUser,
      hasError: hasError ?? this.hasError,
      timestamp: timestamp ?? this.timestamp,
      actions: actions ?? this.actions,
    );
  }
}
