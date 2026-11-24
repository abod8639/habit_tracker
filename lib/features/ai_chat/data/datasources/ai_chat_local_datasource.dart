import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/database/daos/ai_chat_dao.dart';
import 'package:habit_tracker/core/error/exceptions.dart';
import 'package:habit_tracker/core/storage/key_value_storage.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import '../../domain/entities/ai_action_entity.dart';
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

  ChatMessageModel _recordToMessageModel(ChatMessageRecord r) {
    String text = r.content;
    List<AiActionEntity> actions = [];
    final actionRegex = RegExp(r'<!--AI_ACTIONS:(.*?)-->', dotAll: true);
    final match = actionRegex.firstMatch(r.content);
    if (match != null) {
      text = r.content.replaceFirst(match.group(0)!, '').trimRight();
      try {
        final rawList = jsonDecode(match.group(1)!) as List<dynamic>;
        actions = rawList
            .whereType<Map<String, dynamic>>()
            .map((m) => AiActionEntity.fromJson(m))
            .toList();
      } catch (e, stack) {
        AppLogger.warning('Failed to parse actions markup in chat message', tag: 'AiChatLocalDataSource', error: e, stackTrace: stack);
      }
    }
    return ChatMessageModel(
      text: text,
      isUser: r.role == 'user',
      hasError: r.hasError,
      timestamp: r.createdAt,
      actions: actions,
    );
  }

  @override
  Future<List<ChatMessageModel>> getChatHistory({String? sessionId}) async {
    final session = sessionId ?? defaultSessionId;
    try {
      final records = await _dao.getMessagesForSession(session);

      if (records.isNotEmpty) {
        return records.map(_recordToMessageModel).toList();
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
              } catch (e, stack) {
                AppLogger.warning('Failed to remove legacy chat history key', tag: 'AiChatLocalDataSource', error: e, stackTrace: stack);
              }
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

        String contentToStore = msg.text;
        if (msg.actions.isNotEmpty) {
          final actionsJson =
              jsonEncode(msg.actions.map((a) => a.toJson()).toList());
          contentToStore = '$contentToStore\n<!--AI_ACTIONS:$actionsJson-->';
        }

        return ChatMessagesCompanion(
          id: Value(id),
          sessionId: Value(session),
          role: Value(msg.isUser ? 'user' : 'model'),
          content: Value(contentToStore),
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
    } catch (e, stack) {
      AppLogger.warning('Failed to retrieve session summary for $session', tag: 'AiChatLocalDataSource', error: e, stackTrace: stack);
      return null;
    }
  }

  @override
  Future<void> updateSessionSummary(String summary, {String? sessionId}) async {
    final session = sessionId ?? defaultSessionId;
    try {
      await _dao.updateSessionSummary(session, summary);
    } catch (e, stack) {
      AppLogger.warning('Failed to update session summary for $session', tag: 'AiChatLocalDataSource', error: e, stackTrace: stack);
    }
  }

  @override
  Future<List<UserMemoryRecord>> getAllUserMemories() async {
    try {
      return await _dao.getAllUserMemories();
    } catch (e, stack) {
      AppLogger.warning('Failed to retrieve user memories', tag: 'AiChatLocalDataSource', error: e, stackTrace: stack);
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
    } catch (e, stack) {
      AppLogger.warning('Failed to insert user memory ($category)', tag: 'AiChatLocalDataSource', error: e, stackTrace: stack);
    }
  }

  @override
  Future<List<ChatMessageModel>> searchPastDiscussions(
    String query, {
    int limit = 10,
  }) async {
    try {
      final records = await _dao.searchMessages(query, limit: limit);
      return records.map(_recordToMessageModel).toList();
    } catch (e, stack) {
      AppLogger.warning('Failed to search past discussions for query "$query"', tag: 'AiChatLocalDataSource', error: e, stackTrace: stack);
      return [];
    }
  }
}
