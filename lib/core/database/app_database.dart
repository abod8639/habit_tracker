import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'tables/habits_table.dart';
import 'tables/habit_completions_table.dart';
import 'tables/app_metadata_table.dart';
import 'tables/chat_sessions_table.dart';
import 'tables/chat_messages_table.dart';
import 'tables/user_memories_table.dart';
import '../utils/app_logger.dart';
import 'daos/habit_dao.dart';
import 'daos/habit_history_dao.dart';
import 'daos/ai_chat_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Habits,
    HabitCompletions,
    AppMetadata,
    ChatSessions,
    ChatMessages,
    UserMemories,
  ],
  daos: [HabitDao, HabitHistoryDao, AiChatDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
        await _createFts5Tables();
      },
      onUpgrade: (m, from, to) async {
        // Safe, non-destructive migration preserving all user data
        if (from < 2) {
          // Safely create only newly introduced tables if upgrading from v1
          try {
            await m.createTable(habitCompletions);
          } catch (e, stack) {
            AppLogger.warning('Failed to create habitCompletions table during v$from migration', tag: 'AppDatabase', error: e, stackTrace: stack);
          }
          try {
            await m.createTable(appMetadata);
          } catch (e, stack) {
            AppLogger.warning('Failed to create appMetadata table during v$from migration', tag: 'AppDatabase', error: e, stackTrace: stack);
          }
        }
        if (from < 3) {
          try {
            await m.createTable(chatSessions);
          } catch (e, stack) {
            AppLogger.warning('Failed to create chatSessions table during v$from migration', tag: 'AppDatabase', error: e, stackTrace: stack);
          }
          try {
            await m.createTable(chatMessages);
          } catch (e, stack) {
            AppLogger.warning('Failed to create chatMessages table during v$from migration', tag: 'AppDatabase', error: e, stackTrace: stack);
          }
          try {
            await m.createTable(userMemories);
          } catch (e, stack) {
            AppLogger.warning('Failed to create userMemories table during v$from migration', tag: 'AppDatabase', error: e, stackTrace: stack);
          }
          await _createFts5Tables();
        }
        if (from < 4) {
          await ensureHabitCompletionsHasNoForeignKey();
        }
        if (from < 5) {
          await _safeAddHabitColumn(m, habits.createdAtMs, 'created_at_ms');
          await _safeAddHabitColumn(m, habits.updatedAtMs, 'updated_at_ms');
          await _safeAddHabitColumn(m, habits.completedAtMs, 'completed_at_ms');
          await _safeAddHabitColumn(m, habits.isDirty, 'is_dirty');
        }
      },
      beforeOpen: (details) async {
        // Enable WAL mode for high performance concurrency
        await customStatement('PRAGMA journal_mode = WAL;');
        // Remove legacy foreign key constraint from habit_completions if present
        await ensureHabitCompletionsHasNoForeignKey();
        await customStatement('PRAGMA foreign_keys = ON;');
      },
    );
  }

  Future<void> _safeAddHabitColumn(
    Migrator m,
    GeneratedColumn column,
    String sqlColumnName,
  ) async {
    try {
      final info = await customSelect('PRAGMA table_info(habits);').get();
      final exists = info.any(
        (row) => row.data['name']?.toString().toLowerCase() == sqlColumnName,
      );
      if (exists) return;
      await m.addColumn(habits, column);
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to add column $sqlColumnName to habits table during migration: $e',
        tag: 'AppDatabase',
        error: e,
        stackTrace: stack,
      );
    }
  }

  /// Removes any legacy foreign key constraint on [habit_completions] referencing [habits].
  /// In SQLite, foreign keys on history tables prevent syncing completions for deleted habits.
  Future<void> ensureHabitCompletionsHasNoForeignKey() async {
    try {
      final fkList = await customSelect(
        'PRAGMA foreign_key_list(habit_completions);',
      ).get();
      final hasHabitFk = fkList.any(
        (row) => row.data['table']?.toString().toLowerCase() == 'habits',
      );
      if (!hasHabitFk) return;

      AppLogger.info(
        'Detected legacy foreign key on habit_completions. Rebuilding table without foreign key...',
        tag: 'AppDatabase',
      );

      await customStatement('PRAGMA foreign_keys = OFF;');
      await transaction(() async {
        await customStatement('''
          CREATE TABLE IF NOT EXISTS habit_completions_temp (
            habit_id TEXT NOT NULL,
            date_str TEXT NOT NULL,
            is_completed INTEGER NOT NULL DEFAULT 1,
            PRIMARY KEY (habit_id, date_str)
          );
        ''');

        await customStatement('''
          INSERT OR IGNORE INTO habit_completions_temp (habit_id, date_str, is_completed)
          SELECT habit_id, date_str, is_completed FROM habit_completions;
        ''');

        await customStatement('DROP TABLE IF EXISTS habit_completions;');
        await customStatement('ALTER TABLE habit_completions_temp RENAME TO habit_completions;');

        await customStatement('CREATE INDEX IF NOT EXISTS idx_completions_date ON habit_completions (date_str);');
        await customStatement('CREATE INDEX IF NOT EXISTS idx_completions_habit ON habit_completions (habit_id);');
      });
      await customStatement('PRAGMA foreign_keys = ON;');
      AppLogger.info(
        'Successfully migrated habit_completions to remove legacy foreign key',
        tag: 'AppDatabase',
      );
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to migrate habit_completions foreign key: $e',
        tag: 'AppDatabase',
        error: e,
        stackTrace: stack,
      );
    }
  }

  Future<void> _createFts5Tables() async {
    try {
      await customStatement(
        'CREATE VIRTUAL TABLE IF NOT EXISTS chat_messages_fts USING fts5('
        'message_id UNINDEXED, content, tokenize="unicode61");',
      );
      await customStatement('''
        CREATE TRIGGER IF NOT EXISTS chat_messages_ai AFTER INSERT ON chat_messages BEGIN
          INSERT INTO chat_messages_fts(message_id, content) VALUES (new.id, new.content);
        END;
      ''');
      await customStatement('''
        CREATE TRIGGER IF NOT EXISTS chat_messages_ad AFTER DELETE ON chat_messages BEGIN
          DELETE FROM chat_messages_fts WHERE message_id = old.id;
        END;
      ''');
    } catch (e, stack) {
      AppLogger.warning('FTS5 virtual tables could not be created; fallback to LIKE queries will be used', tag: 'AppDatabase', error: e, stackTrace: stack);
    }
  }

  /// Safe connection opening with fallback to in-memory SQLite if file system access fails
  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      try {
        final dbFolder = await getApplicationDocumentsDirectory();
        final file = File(p.join(dbFolder.path, 'habit_tracker.sqlite'));
        return NativeDatabase.createInBackground(file);
      } catch (e, stack) {
        AppLogger.error('Failed to open database on filesystem, falling back to in-memory database', tag: 'AppDatabase', error: e, stackTrace: stack);
        return NativeDatabase.memory();
      }
    });
  }

  /// Fast connectivity and health check ping for the database
  Future<bool> ping() async {
    try {
      final res = await customSelect('SELECT 1').getSingle().timeout(
        const Duration(seconds: 3),
      );
      return res.data.isNotEmpty;
    } catch (e, stack) {
      AppLogger.warning('Database ping failed', tag: 'AppDatabase', error: e, stackTrace: stack);
      return false;
    }
  }
}
