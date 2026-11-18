import 'package:dartz/dartz.dart';
import 'package:habit_tracker/core/error/failures.dart';
import '../../domain/services/chat_context_optimizer.dart';
import '../entities/chat_message_entity.dart';

typedef ToolHandler = Future<Map<String, Object?>> Function(
  String functionName,
  Map<String, Object?> arguments,
);

abstract class AiChatRepository {
  /// Fetches stored conversation history.
  Future<Either<Failure, List<ChatMessageEntity>>> getChatHistory();

  /// Persists recent chat messages.
  Future<Either<Failure, void>> saveChatHistory(
    List<ChatMessageEntity> messages,
  );

  /// Clears stored chat history.
  Future<Either<Failure, void>> clearChatHistory();

  /// Retrieves the active cumulative summary of the conversation.
  Future<Either<Failure, String?>> getSessionSummary();

  /// Updates the cumulative summary of earlier messages.
  Future<Either<Failure, void>> updateSessionSummary(String summary);

  /// Fetches persistent user profile facts (constraints, goals, schedules).
  Future<Either<Failure, List<UserMemoryFact>>> getUserMemories();

  /// Stores a new permanent user fact in long-term memory.
  Future<Either<Failure, void>> saveUserMemory(String category, String fact);

  /// Searches past discussions and advice via full-text search.
  Future<Either<Failure, List<ChatMessageEntity>>> searchPastDiscussions(
    String query,
  );

  /// Initializes the conversational session with context, history, and tool callback.
  void initChatSession({
    required String systemInstruction,
    required List<ChatMessageEntity> history,
    ToolHandler? toolHandler,
  });

  /// Sends a message and receives streaming chunks wrapped in Either to safely report failures.
  Stream<Either<Failure, String>> sendMessageStream(String message);
}
