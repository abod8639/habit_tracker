// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_chat_dao.dart';

// ignore_for_file: type=lint
mixin _$AiChatDaoMixin on DatabaseAccessor<AppDatabase> {
  $ChatSessionsTable get chatSessions => attachedDatabase.chatSessions;
  $ChatMessagesTable get chatMessages => attachedDatabase.chatMessages;
  $UserMemoriesTable get userMemories => attachedDatabase.userMemories;
  AiChatDaoManager get managers => AiChatDaoManager(this);
}

class AiChatDaoManager {
  final _$AiChatDaoMixin _db;
  AiChatDaoManager(this._db);
  $$ChatSessionsTableTableManager get chatSessions =>
      $$ChatSessionsTableTableManager(_db.attachedDatabase, _db.chatSessions);
  $$ChatMessagesTableTableManager get chatMessages =>
      $$ChatMessagesTableTableManager(_db.attachedDatabase, _db.chatMessages);
  $$UserMemoriesTableTableManager get userMemories =>
      $$UserMemoriesTableTableManager(_db.attachedDatabase, _db.userMemories);
}
