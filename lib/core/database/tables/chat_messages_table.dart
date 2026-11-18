import 'package:drift/drift.dart';
import 'chat_sessions_table.dart';

@DataClassName('ChatMessageRecord')
class ChatMessages extends Table {
  TextColumn get id => text()();
  TextColumn get sessionId => text().references(ChatSessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get role => text()(); // 'user' or 'model'
  TextColumn get content => text()();
  IntColumn get tokenCount => integer().withDefault(const Constant(0))();
  BoolColumn get hasError => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
