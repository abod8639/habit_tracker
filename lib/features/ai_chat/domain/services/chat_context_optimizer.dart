import '../../domain/entities/chat_message_entity.dart';

class OptimizedChatContext {
  /// The most recent messages to be sent in the active conversation window
  final List<ChatMessageEntity> windowMessages;

  /// The cumulative summary of older messages that fell outside the window
  final String? activeSummary;

  /// True if there are unsummarized messages older than the sliding window
  final bool needsSummarization;

  /// The slice of messages that need to be summarized and archived
  final List<ChatMessageEntity> messagesToSummarize;

  const OptimizedChatContext({
    required this.windowMessages,
    this.activeSummary,
    this.needsSummarization = false,
    this.messagesToSummarize = const [],
  });
}

class UserMemoryFact {
  final int id;
  final String category;
  final String fact;
  final double confidence;

  const UserMemoryFact({
    required this.id,
    required this.category,
    required this.fact,
    this.confidence = 1.0,
  });
}

/// Domain service responsible for context window optimization, sliding window pruning,
/// and injecting persistent long-term memory facts into LLM prompts.
class ChatContextOptimizer {
  /// Default sliding window size (number of recent messages kept in full fidelity)
  static const int defaultWindowSize = 8;

  /// Optimizes conversation history by maintaining a sliding window of recent messages
  /// and flagging older messages for background summarization.
  static OptimizedChatContext optimize({
    required List<ChatMessageEntity> fullHistory,
    String? existingSummary,
    int windowSize = defaultWindowSize,
  }) {
    if (fullHistory.length <= windowSize) {
      return OptimizedChatContext(
        windowMessages: fullHistory,
        activeSummary: existingSummary,
        needsSummarization: false,
      );
    }

    final splitIndex = fullHistory.length - windowSize;
    final messagesToSummarize = fullHistory.sublist(0, splitIndex);
    final windowMessages = fullHistory.sublist(splitIndex);

    return OptimizedChatContext(
      windowMessages: windowMessages,
      activeSummary: existingSummary,
      needsSummarization: true,
      messagesToSummarize: messagesToSummarize,
    );
  }

  /// Formats persistent user profile facts (constraints, goals, schedules)
  /// into a structured and token-efficient prompt segment.
  static String formatUserMemories(
    List<UserMemoryFact> memories, {
    required bool isArabic,
  }) {
    if (memories.isEmpty) return '';

    final buffer = StringBuffer();
    buffer.writeln(
      isArabic
          ? '\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n'
              '✦ الذاكرة طويلة المدى وحقائق المستخدم الدائمة (LONG-TERM USER MEMORY):\n'
              'استحضر هذه الحقائق الشخصية والقيود والتفضيلات التي ذكرها المستخدم سابقاً في كل نصيحة:\n'
          : '\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n'
              '✦ LONG-TERM USER MEMORY & PERSISTENT FACTS:\n'
              'Weave these personal constraints, goals, and lifestyle facts into your guidance:\n',
    );

    for (final m in memories) {
      final categoryLabel = _mapCategory(m.category, isArabic);
      buffer.writeln('- [$categoryLabel]: ${m.fact}');
    }

    return buffer.toString();
  }

  /// Appends conversation summary and long-term memory into the base system prompt
  static String enrichSystemPrompt({
    required String baseSystemPrompt,
    String? conversationSummary,
    List<UserMemoryFact> userMemories = const [],
    required bool isArabic,
  }) {
    final buffer = StringBuffer(baseSystemPrompt);

    if (userMemories.isNotEmpty) {
      buffer.write(formatUserMemories(userMemories, isArabic: isArabic));
    }

    if (conversationSummary != null && conversationSummary.trim().isNotEmpty) {
      buffer.writeln(
        isArabic
            ? '\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n'
                '✦ ملخص سياق المحادثات السابقة (PREVIOUS CONVERSATION CONTEXT):\n'
                '$conversationSummary\n'
            : '\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n'
                '✦ SUMMARY OF PREVIOUS CONVERSATION TOPICS:\n'
                '$conversationSummary\n',
      );
    }

    return buffer.toString();
  }

  static String _mapCategory(String cat, bool isArabic) {
    switch (cat.toLowerCase().trim()) {
      case 'constraint':
      case 'injury':
      case 'health':
        return isArabic ? 'قيد صحي / ظرف' : 'Constraint / Health';
      case 'goal':
      case 'vision':
        return isArabic ? 'هدف شخصي' : 'Goal';
      case 'preference':
        return isArabic ? 'تفضيل' : 'Preference';
      case 'schedule':
      case 'routine':
        return isArabic ? 'جدول وأوقات' : 'Schedule';
      default:
        return isArabic ? 'ملاحظة خاصة' : 'Note';
    }
  }
}
