import 'package:drift/drift.dart';

@DataClassName('UserMemoryRecord')
class UserMemories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get category => text()(); // 'constraint', 'preference', 'goal', 'schedule'
  TextColumn get fact => text()();
  RealColumn get confidence => real().withDefault(const Constant(1.0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
