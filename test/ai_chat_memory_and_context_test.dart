import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/database/daos/ai_chat_dao.dart';
import 'package:habit_tracker/features/ai_chat/data/datasources/ai_chat_local_datasource.dart';
import 'package:habit_tracker/features/ai_chat/data/datasources/ai_chat_payload_processor.dart';
import 'package:habit_tracker/features/ai_chat/data/datasources/ai_chat_tools.dart';
import 'package:habit_tracker/features/ai_chat/data/models/chat_message_model.dart';
import 'package:habit_tracker/features/ai_chat/domain/entities/chat_message_entity.dart';
import 'package:habit_tracker/features/ai_chat/domain/services/chat_context_optimizer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late AiChatDao chatDao;
  late AiChatLocalDataSource localDataSource;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    chatDao = db.aiChatDao;
    localDataSource = AiChatLocalDataSourceImpl(dao: chatDao);
  });

  tearDown(() async {
    await db.close();
  });

  group('ChatContextOptimizer Tests', () {
    test('Keeps history intact when count is within sliding window size', () {
      final messages = List.generate(
        5,
        (i) => ChatMessageEntity(
          text: 'Message $i',
          isUser: i % 2 == 0,
        ),
      );

      final result = ChatContextOptimizer.optimize(
        fullHistory: messages,
        existingSummary: 'Existing summary',
        windowSize: 8,
      );

      expect(result.windowMessages.length, 5);
      expect(result.needsSummarization, isFalse);
      expect(result.messagesToSummarize, isEmpty);
      expect(result.activeSummary, 'Existing summary');
    });

    test('Prunes older messages outside sliding window and flags summarization', () {
      final messages = List.generate(
        15,
        (i) => ChatMessageEntity(
          text: 'Message $i',
          isUser: i % 2 == 0,
        ),
      );

      final result = ChatContextOptimizer.optimize(
        fullHistory: messages,
        windowSize: 8,
      );

      expect(result.windowMessages.length, 8);
      expect(result.windowMessages.first.text, 'Message 7');
      expect(result.windowMessages.last.text, 'Message 14');
      expect(result.needsSummarization, isTrue);
      expect(result.messagesToSummarize.length, 7);
      expect(result.messagesToSummarize.first.text, 'Message 0');
      expect(result.messagesToSummarize.last.text, 'Message 6');
    });

    test('Enriches system prompt with persistent user memories and summary in Arabic', () {
      const basePrompt = 'أنت مدرب ذكي متخصص في العادات.';
      const summary = 'ناقش المستخدم صعوبة الاستيقاظ في السادسة صباحاً.';
      final memories = [
        const UserMemoryFact(
          id: 1,
          category: 'constraint',
          fact: 'يعاني من إصابة في أوتار الركبة تمنعه من القفز.',
        ),
        const UserMemoryFact(
          id: 2,
          category: 'goal',
          fact: 'هدفه إنهاء كتاب في 30 يوماً.',
        ),
      ];

      final enriched = ChatContextOptimizer.enrichSystemPrompt(
        baseSystemPrompt: basePrompt,
        conversationSummary: summary,
        userMemories: memories,
        isArabic: true,
      );

      expect(enriched.contains(basePrompt), isTrue);
      expect(enriched.contains('الذاكرة طويلة المدى'), isTrue);
      expect(enriched.contains('إصابة في أوتار الركبة'), isTrue);
      expect(enriched.contains('إنهاء كتاب'), isTrue);
      expect(enriched.contains('ملخص سياق المحادثات السابقة'), isTrue);
      expect(enriched.contains(summary), isTrue);
    });
  });

  group('Drift SQLite Chat & Long-term Memory Persistence Tests', () {
    test('Persists, retrieves, and updates session summary', () async {
      await localDataSource.saveChatHistory(
        [
          const ChatMessageModel(text: 'Hello coach', isUser: true),
          const ChatMessageModel(text: 'Welcome! How can I help?', isUser: false),
        ],
        sessionId: 'test_session_1',
      );

      final history = await localDataSource.getChatHistory(sessionId: 'test_session_1');
      expect(history.length, 2);
      expect(history[0].text, 'Hello coach');
      expect(history[1].text, 'Welcome! How can I help?');

      await localDataSource.updateSessionSummary(
        'User greeted and asked for habit advice.',
        sessionId: 'test_session_1',
      );

      final summary = await localDataSource.getSessionSummary(sessionId: 'test_session_1');
      expect(summary, 'User greeted and asked for habit advice.');
    });

    test('Stores and retrieves long-term user memories', () async {
      await localDataSource.saveUserMemory(
        'constraint',
        'User works night shifts from 10 PM to 6 AM.',
      );
      await localDataSource.saveUserMemory(
        'preference',
        'Prefers outdoor running over gym.',
      );

      final memories = await localDataSource.getAllUserMemories();
      expect(memories.length, 2);
      expect(memories.any((m) => m.category == 'constraint'), isTrue);
      expect(memories.any((m) => m.fact.contains('night shifts')), isTrue);
    });

    test('Searches past chat messages using keyword search', () async {
      await localDataSource.saveChatHistory(
        [
          const ChatMessageModel(text: 'I want to drink 2 liters of water daily', isUser: true),
          const ChatMessageModel(text: 'Great! Try keeping a water bottle nearby.', isUser: false),
          const ChatMessageModel(text: 'What about reading books?', isUser: true),
        ],
        sessionId: 'search_session',
      );

      final matches = await localDataSource.searchPastDiscussions('water');
      expect(matches.length, 2);
      expect(matches.every((m) => m.text.contains('water') || m.text.contains('Water')), isTrue);
    });
  });

  group('AiChatTools Definition Tests', () {
    test('Builds all 3 core callable tools for Gemini function calling', () {
      final tool = AiChatTools.buildTools();
      expect(tool.functionDeclarations, isNotNull);
      final names = tool.functionDeclarations!.map((f) => f.name).toList();

      expect(names, contains(AiChatTools.fnGetHabitDetailedStats));
      expect(names, contains(AiChatTools.fnSaveUserMemoryFact));
      expect(names, contains(AiChatTools.fnSearchPastDiscussions));
    });
  });

  group('AiChatPayloadProcessor Streaming Chunk Tests', () {
    test('Preserves leading/trailing spaces and newlines across streamed Markdown chunks', () async {
      final chunks = [
        'That is solid ',
        'behavioural equity!\n\n',
        '| العادة | الحالة |\n',
        '| :--- | :--- |\n',
        '| **تمارين** | قيد الانتظار |\n',
      ];

      final buffer = StringBuffer();
      for (final chunk in chunks) {
        final processed = await AiChatPayloadProcessor.processMarkdown(chunk);
        buffer.write(processed);
      }

      expect(
        buffer.toString(),
        'That is solid behavioural equity!\n\n'
        '| العادة | الحالة |\n'
        '| :--- | :--- |\n'
        '| **تمارين** | قيد الانتظار |\n',
      );
    });
  });
}
