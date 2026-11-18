import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/database/daos/ai_chat_dao.dart';
import 'package:habit_tracker/core/error/exceptions.dart';
import 'package:habit_tracker/core/storage/key_value_storage.dart';
import '../models/chat_message_model.dart';
import 'ai_chat_payload_processor.dart';

abstract class AiChatLocalDataSource {
  Future<List<ChatMessageModel>> getChatHistory({String? sessionId});
  Future<void> saveChatHistory(
    List<ChatMessageModel> messages, {
    String? sessionId,
  });
  Future<void> clearChatHistory({String? sessionId});
  Future<String?> getSessionSummary({String? sessionId});
  Future<void> updateSessionSummary(String summary, {String? sessionId});
  Future<List<UserMemoryRecord>> getAllUserMemories();
  Future<void> saveUserMemory(String category, String fact);
  Future<List<ChatMessageModel>> searchPastDiscussions(
    String query, {
    int limit = 10,
  });
}

class AiChatLocalDataSourceImpl implements AiChatLocalDataSource {
  static const String defaultSessionId = 'active_coach_session';
  static const String legacyHistoryKey = 'ai_chat_history';

  final AiChatDao _dao;
  final KeyValueStorage? _legacyStorage;

  AiChatLocalDataSourceImpl({
    required AiChatDao dao,
    KeyValueStorage? legacyStorage,
  })  : _dao = dao,
        _legacyStorage = legacyStorage;

  @override
  Future<List<ChatMessageModel>> getChatHistory({String? sessionId}) async {
    final session = sessionId ?? defaultSessionId;
    try {
      final records = await _dao.getMessagesForSession(session);

      if (records.isNotEmpty) {
        return records.map((r) {
          return ChatMessageModel(
            text: r.content,
            isUser: r.role == 'user',
            hasError: r.hasError,
            timestamp: r.createdAt,
          );
        }).toList();
      }

      final legacy = _legacyStorage;
      if (legacy != null) {
        final raw = await legacy.getRawMetadata(legacyHistoryKey);
        if (raw != null && raw.trim().isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is List && decoded.isNotEmpty) {
            final legacyMessages =
                await AiChatPayloadProcessor.parseMessages(decoded);
            if (legacyMessages.isNotEmpty) {
              await saveChatHistory(legacyMessages, sessionId: session);
              try {
                await legacy.remove(legacyHistoryKey);
              } catch (_) {}
              return legacyMessages;
            }
          }
        }
      }

      return [];
    } catch (e) {
      throw CacheException('Failed to read chat history from SQLite: $e');
    }
  }

  @override
  Future<void> saveChatHistory(
    List<ChatMessageModel> messages, {
    String? sessionId,
  }) async {
    final session = sessionId ?? defaultSessionId;
    try {
      // Ensure session exists
      await _dao.upsertSession(
        ChatSessionsCompanion(
          id: Value(session),
          updatedAt: Value(DateTime.now()),
        ),
      );

      // Overwrite/sync messages for this session
      await _dao.clearMessagesForSession(session);

      final companions = messages.asMap().entries.map((entry) {
        final index = entry.key;
        final msg = entry.value;
        final timestamp =
            msg.timestamp ?? DateTime.now().add(Duration(milliseconds: index));
        final id = '${session}_${timestamp.millisecondsSinceEpoch}_$index';

        return ChatMessagesCompanion(
          id: Value(id),
          sessionId: Value(session),
          role: Value(msg.isUser ? 'user' : 'model'),
          content: Value(msg.text),
          hasError: Value(msg.hasError),
          createdAt: Value(timestamp),
        );
      }).toList();

      await _dao.insertMessages(companions);
    } catch (e) {
      throw CacheException('Failed to write chat history to SQLite: $e');
    }
  }

  @override
  Future<void> clearChatHistory({String? sessionId}) async {
    final session = sessionId ?? defaultSessionId;
    try {
      await _dao.clearMessagesForSession(session);
      await _dao.updateSessionSummary(session, '');
    } catch (e) {
      throw CacheException('Failed to clear chat history in SQLite: $e');
    }
  }

  @override
  Future<String?> getSessionSummary({String? sessionId}) async {
    final session = sessionId ?? defaultSessionId;
    try {
      final rec = await _dao.getSession(session);
      return rec?.summary;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> updateSessionSummary(String summary, {String? sessionId}) async {
    final session = sessionId ?? defaultSessionId;
    try {
      await _dao.updateSessionSummary(session, summary);
    } catch (_) {}
  }

  @override
  Future<List<UserMemoryRecord>> getAllUserMemories() async {
    try {
      return await _dao.getAllUserMemories();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> saveUserMemory(String category, String fact) async {
    try {
      await _dao.insertUserMemory(
        UserMemoriesCompanion(
          category: Value(category.trim()),
          fact: Value(fact.trim()),
          updatedAt: Value(DateTime.now()),
        ),
      );
    } catch (_) {}
  }

  @override
  Future<List<ChatMessageModel>> searchPastDiscussions(
    String query, {
    int limit = 10,
  }) async {
    try {
      final records = await _dao.searchMessages(query, limit: limit);
      return records
          .map(
            (r) => ChatMessageModel(
              text: r.content,
              isUser: r.role == 'user',
              hasError: r.hasError,
              timestamp: r.createdAt,
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }
}
