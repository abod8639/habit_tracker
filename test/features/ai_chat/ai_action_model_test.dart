import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/ai_chat/data/models/chat_message_model.dart';
import 'package:habit_tracker/features/ai_chat/domain/entities/ai_action_entity.dart';
import 'package:habit_tracker/features/ai_chat/domain/entities/chat_message_entity.dart';

void main() {
  group('AiActionEntity Serialization & Deserialization Tests', () {
    test('Serializes and deserializes completeHabit action correctly', () {
      final now = DateTime.now();
      final action = AiActionEntity(
        id: 'act_123',
        type: AiActionType.completeHabit,
        title: 'Habit Completed',
        habitName: 'Drink Water',
        payload: {'isCompleted': true},
        timestamp: now,
        status: AiActionStatus.completed,
      );

      final json = action.toJson();
      expect(json['id'], 'act_123');
      expect(json['type'], 'completeHabit');
      expect(json['title'], 'Habit Completed');
      expect(json['habitName'], 'Drink Water');
      expect(json['payload']['isCompleted'], true);
      expect(json['status'], 'completed');

      final reconstructed = AiActionEntity.fromJson(json);
      expect(reconstructed.id, action.id);
      expect(reconstructed.type, AiActionType.completeHabit);
      expect(reconstructed.title, action.title);
      expect(reconstructed.habitName, 'Drink Water');
      expect(reconstructed.payload['isCompleted'], true);
      expect(reconstructed.status, AiActionStatus.completed);
    });

    test('Serializes and deserializes createRoutine with habitNames list', () {
      final action = AiActionEntity(
        id: 'act_rout',
        type: AiActionType.createRoutine,
        title: 'Morning Routine',
        habitNames: ['Hydrate', 'Meditate', 'Journal'],
        timestamp: DateTime(2026, 11, 24),
      );

      final json = action.toJson();
      expect(json['habitNames'], ['Hydrate', 'Meditate', 'Journal']);

      final reconstructed = AiActionEntity.fromJson(json);
      expect(reconstructed.habitNames, ['Hydrate', 'Meditate', 'Journal']);
      expect(reconstructed.type, AiActionType.createRoutine);
    });

    test('Fallback to defaults on invalid json data', () {
      final fallback = AiActionEntity.fromJson({
        'type': 'unknown_future_type',
        'status': 'unknown_status',
      });
      expect(fallback.type, AiActionType.createHabit);
      expect(fallback.status, AiActionStatus.completed);
      expect(fallback.title, '');
    });

    test('copyWith properly updates fields and status', () {
      final action = AiActionEntity(
        id: 'act_1',
        type: AiActionType.completeHabit,
        title: 'Title',
        timestamp: DateTime.now(),
        status: AiActionStatus.completed,
      );

      final updated = action.copyWith(status: AiActionStatus.undone);
      expect(updated.status, AiActionStatus.undone);
      expect(updated.id, action.id);
    });
  });

  group('ChatMessageModel Actions Integration & Backward Compatibility', () {
    test('ChatMessageModel with actions converts to and from json', () {
      final action = AiActionEntity(
        id: 'act_456',
        type: AiActionType.createHabit,
        title: 'Habit Created',
        habitName: 'Read 20 mins',
        timestamp: DateTime.now(),
      );

      final message = ChatMessageModel(
        text: 'I added the reading habit for you!',
        isUser: false,
        actions: [action],
      );

      final json = message.toJson();
      expect(json['text'], 'I added the reading habit for you!');
      expect(json['actions'], isA<List>());
      expect((json['actions'] as List).length, 1);

      final restored = ChatMessageModel.fromJson(json);
      expect(restored.text, message.text);
      expect(restored.actions.length, 1);
      expect(restored.actions.first.habitName, 'Read 20 mins');
      expect(restored.actions.first.type, AiActionType.createHabit);
    });

    test('Backward compatibility: message without actions returns empty list', () {
      final json = {
        'text': 'Hello coach!',
        'isUser': true,
        'hasError': false,
      };

      final restored = ChatMessageModel.fromJson(json);
      expect(restored.text, 'Hello coach!');
      expect(restored.isUser, isTrue);
      expect(restored.actions, isEmpty);
    });

    test('ChatMessageModel.fromEntity preserves actions', () {
      final entity = ChatMessageEntity(
        text: 'Done!',
        isUser: false,
        actions: [
          AiActionEntity(
            id: 'a1',
            type: AiActionType.deleteHabit,
            title: 'Deleted',
            habitName: 'Smoking',
            timestamp: DateTime.now(),
          ),
        ],
      );

      final model = ChatMessageModel.fromEntity(entity);
      expect(model.actions.length, 1);
      expect(model.actions.first.habitName, 'Smoking');
    });

    test('Invisible markup encoding and decoding in text content', () {
      final action = AiActionEntity(
        id: 'a99',
        type: AiActionType.completeHabit,
        title: 'Done',
        habitName: 'Running',
        timestamp: DateTime(2026, 11, 24),
      );

      final rawText = 'I marked Running as complete today!';
      final actionsJson = jsonEncode([action.toJson()]);
      final storedContent = '$rawText\n<!--AI_ACTIONS:$actionsJson-->';

      // Simulate decoding in DataSource
      String extractedText = storedContent;
      List<AiActionEntity> extractedActions = [];
      final regex = RegExp(r'<!--AI_ACTIONS:(.*?)-->', dotAll: true);
      final match = regex.firstMatch(storedContent);
      if (match != null) {
        extractedText = storedContent.replaceFirst(match.group(0)!, '').trimRight();
        final rawList = jsonDecode(match.group(1)!) as List<dynamic>;
        extractedActions = rawList
            .whereType<Map<String, dynamic>>()
            .map((m) => AiActionEntity.fromJson(m))
            .toList();
      }

      expect(extractedText, rawText);
      expect(extractedActions.length, 1);
      expect(extractedActions.first.habitName, 'Running');
      expect(extractedActions.first.type, AiActionType.completeHabit);
    });
  });
}
