import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/database/app_database.dart';
import 'package:habit_tracker/core/error/exceptions.dart';
import 'package:habit_tracker/core/storage/key_value_storage.dart';

void main() {
  late AppDatabase db;
  late KeyValueStorage storage;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    storage = KeyValueStorage(db);
    await storage.init();
  });

  tearDown(() async {
    await db.close();
  });

  group('KeyValueStorage primitive read & write operations', () {
    test('Stores and retrieves strings with fallback defaults', () async {
      expect(storage.getString('theme'), isNull);
      expect(storage.getString('theme', defaultValue: 'dark'), equals('dark'));

      await storage.setString('theme', 'light');
      expect(storage.getString('theme'), equals('light'));
    });

    test('Stores and retrieves booleans', () async {
      expect(storage.getBool('notifications'), isFalse);
      expect(storage.getBool('notifications', defaultValue: true), isTrue);

      await storage.setBool('notifications', true);
      expect(storage.getBool('notifications'), isTrue);

      await storage.setBool('notifications', false);
      expect(storage.getBool('notifications'), isFalse);
    });

    test('Stores and retrieves integers', () async {
      expect(storage.getInt('streak'), isNull);
      expect(storage.getInt('streak', defaultValue: 0), equals(0));

      await storage.setInt('streak', 42);
      expect(storage.getInt('streak'), equals(42));
    });

    test('Removes keys correctly from memory and DB', () async {
      await storage.setString('temp_key', 'temp_val');
      expect(storage.getString('temp_key'), equals('temp_val'));

      await storage.remove('temp_key');
      expect(storage.getString('temp_key'), isNull);
    });
  });

  group('KeyValueStorage JSON serialization & corruption resilience', () {
    test('Stores and retrieves JSON map', () async {
      final data = {'name': 'Running', 'target': 5, 'active': true};
      await storage.setJson('habit_cfg', data);

      final retrieved = storage.getJson('habit_cfg');
      expect(retrieved, isNotNull);
      expect(retrieved!['name'], equals('Running'));
      expect(retrieved['target'], equals(5));
      expect(retrieved['active'], isTrue);
    });

    test('Stores and retrieves JSON list', () async {
      final list = ['apple', 'banana', 'orange'];
      await storage.setJson('fruits', list);

      final retrieved = storage.getJsonList('fruits');
      expect(retrieved, equals(list));
    });

    test('Gracefully returns null when stored string is invalid/corrupt JSON', () async {
      await storage.setString('corrupted_map', '{invalid json payload');
      expect(storage.getJson('corrupted_map'), isNull);

      await storage.setString('corrupted_list', 'not a list at all');
      expect(storage.getJsonList('corrupted_list'), isNull);
    });

    test('Throws ParsingException when attempting to setJson on non-serializable object', () async {
      expect(
        () => storage.setJson('unsupported', {'closure': () => 42}),
        throwsA(isA<ParsingException>()),
      );
    });
  });

  group('KeyValueStorage raw metadata & clear', () {
    test('Raw metadata read and write works without polluting RAM cache', () async {
      await storage.setRawMetadata('large_history', 'very large chat history content');
      expect(storage.getString('large_history'), isNull);

      final readValue = await storage.getRawMetadata('large_history');
      expect(readValue, equals('very large chat history content'));
    });

    test('clear removes app preference keys', () async {
      await storage.setString('pref_1', 'val1');
      await storage.setString('pref_2', 'val2');
      expect(storage.getString('pref_1'), equals('val1'));

      await storage.clear();
      expect(storage.getString('pref_1'), isNull);
      expect(storage.getString('pref_2'), isNull);
    });

    test('Database close causes writes to throw CacheException with preserved stack trace', () async {
      await db.close();

      expect(
        () => storage.setString('fail_key', 'val'),
        throwsA(isA<CacheException>()),
      );
    });
  });
}
