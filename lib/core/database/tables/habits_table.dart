import 'package:drift/drift.dart';

@DataClassName('HabitRecord')
class Habits extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  IntColumn get colorValue => integer().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  IntColumn get createdAtMs => integer().nullable()();
  IntColumn get updatedAtMs => integer().nullable()();
  IntColumn get completedAtMs => integer().nullable()();
  BoolColumn get isDirty => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
