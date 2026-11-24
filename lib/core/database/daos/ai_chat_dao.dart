import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/chat_sessions_table.dart';
import '../tables/chat_messages_table.dart';
import '../tables/user_memories_table.dart';
import '../../utils/app_logger.dart';

part 'ai_chat_dao.g.dart';

@DriftAccessor(tables: [ChatSessions, ChatMessages, UserMemories])
class AiChatDao extends DatabaseAccessor<AppDatabase> with _$AiChatDaoMixin {
  AiChatDao(super.db);

  static const Duration _defaultTimeout = Duration(seconds: 5);

  // ── SESSIONS ──────────────────────────────────────────────────────────────

  Future<ChatSessionRecord?> getSession(String sessionId) {
    return (select(chatSessions)..where((t) => t.id.equals(sessionId)))
        .getSingleOrNull()
        .timeout(_defaultTimeout);
  }

  Future<void> upsertSession(ChatSessionsCompanion session) {
    return into(chatSessions)
        .insertOnConflictUpdate(session)
        .timeout(_defaultTimeout);
  }

  Future<void> updateSessionSummary(String sessionId, String summary) {
    return (update(chatSessions)..where((t) => t.id.equals(sessionId)))
        .write(ChatSessionsCompanion(
          summary: Value(summary),
          updatedAt: Value(DateTime.now()),
        ))
        .timeout(_defaultTimeout);
  }

  // ── MESSAGES ──────────────────────────────────────────────────────────────

  Future<List<ChatMessageRecord>> getMessagesForSession(
    String sessionId, {
    int? limit,
  }) {
    final query = select(chatMessages)
      ..where((t) => t.sessionId.equals(sessionId))
      ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]);

    if (limit != null) {
      query.limit(limit);
    }
    return query.get().timeout(_defaultTimeout);
  }

  Future<void> insertMessage(ChatMessagesCompanion message) {
    return into(chatMessages)
        .insertOnConflictUpdate(message)
        .timeout(_defaultTimeout);
  }

  Future<void> insertMessages(List<ChatMessagesCompanion> messages) async {
    await batch((b) {
      b.insertAllOnConflictUpdate(chatMessages, messages);
    }).timeout(_defaultTimeout);
  }

  Future<void> clearMessagesForSession(String sessionId) {
    return (delete(chatMessages)..where((t) => t.sessionId.equals(sessionId)))
        .go()
        .timeout(_defaultTimeout);
  }

  /// Full-Text Search or LIKE pattern search across past discussions
  Future<List<ChatMessageRecord>> searchMessages(
    String query, {
    String? sessionId,
    int limit = 20,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return [];

    try {
      // First attempt FTS5 match query if virtual table exists
      final results = await customSelect(
        'SELECT m.* FROM chat_messages m '
        'JOIN chat_messages_fts fts ON m.id = fts.message_id '
        'WHERE chat_messages_fts MATCH :query '
        '${sessionId != null ? "AND m.session_id = :sessionId " : ""}'
        'ORDER BY m.created_at DESC LIMIT :limit;',
        variables: [
          Variable.withString(trimmed),
          if (sessionId != null) Variable.withString(sessionId),
          Variable.withInt(limit),
        ],
        readsFrom: {chatMessages},
      ).get().timeout(const Duration(seconds: 3));

      if (results.isNotEmpty) {
        return results.map((row) => chatMessages.map(row.data)).toList();
      }
    } catch (e, stack) {
      AppLogger.warning('FTS5 search failed, falling back to LIKE query for "$trimmed"', tag: 'AiChatDao', error: e, stackTrace: stack);
    }

    // Resilient fallback to SQLite LIKE query
    final fallbackQuery = select(chatMessages)
      ..where((t) => t.content.like('%$trimmed%'));

    if (sessionId != null) {
      fallbackQuery.where((t) => t.sessionId.equals(sessionId));
    }

    fallbackQuery
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
      ..limit(limit);

    return fallbackQuery.get().timeout(_defaultTimeout);
  }

  // ── USER MEMORIES (LONG-TERM FACTS) ────────────────────────────────────────

  Future<List<UserMemoryRecord>> getAllUserMemories() {
    return (select(userMemories)
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get()
        .timeout(_defaultTimeout);
  }

  Future<List<UserMemoryRecord>> getUserMemoriesByCategory(String category) {
    return (select(userMemories)
          ..where((t) => t.category.equals(category))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get()
        .timeout(_defaultTimeout);
  }

  Future<int> insertUserMemory(UserMemoriesCompanion memory) {
    return into(userMemories).insert(memory).timeout(_defaultTimeout);
  }

  Future<bool> deleteUserMemory(int id) async {
    final deleted = await (delete(userMemories)..where((t) => t.id.equals(id)))
        .go()
        .timeout(_defaultTimeout);
    return deleted > 0;
  }

  Future<void> clearAllUserMemories() {
    return delete(userMemories).go().timeout(_defaultTimeout);
  }

  Future<List<UserMemoryRecord>> searchMemories(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return getAllUserMemories();

    return (select(userMemories)
          ..where((t) => t.fact.like('%$trimmed%') | t.category.like('%$trimmed%'))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .get()
        .timeout(_defaultTimeout);
  }
}
