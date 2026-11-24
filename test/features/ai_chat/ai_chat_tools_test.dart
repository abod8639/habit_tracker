import 'package:flutter_test/flutter_test.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:habit_tracker/features/ai_chat/data/datasources/ai_chat_tools.dart';

void main() {
  group('AiChatTools Comprehensive Declarations & Schema Tests', () {
    test('Builds all 10 callable tools for Gemini function calling', () {
      final tool = AiChatTools.buildTools();
      expect(tool.functionDeclarations, isNotNull);
      final names = tool.functionDeclarations!.map((f) => f.name).toSet();

      // Legacy context & memory tools
      expect(names, contains(AiChatTools.fnGetHabitDetailedStats));
      expect(names, contains(AiChatTools.fnSaveUserMemoryFact));
      expect(names, contains(AiChatTools.fnSearchPastDiscussions));

      // New Agentic Action Tools
      expect(names, contains(AiChatTools.fnCreateHabit));
      expect(names, contains(AiChatTools.fnCreateHabitRoutine));
      expect(names, contains(AiChatTools.fnCompleteHabit));
      expect(names, contains(AiChatTools.fnUpdateHabit));
      expect(names, contains(AiChatTools.fnDeleteHabit));
      expect(names, contains(AiChatTools.fnScheduleHabitReminder));
      expect(names, contains(AiChatTools.fnAnalyzeHabitPerformance));
      expect(names.length, 10);
    });

    test('createHabit has habitName as required property', () {
      final tool = AiChatTools.buildTools();
      final decl = tool.functionDeclarations!
          .firstWhere((f) => f.name == AiChatTools.fnCreateHabit);

      expect(decl.description, isNotEmpty);
      expect(decl.parameters, isNotNull);
      expect(decl.parameters!.properties!.containsKey('habitName'), isTrue);
      expect(decl.parameters!.properties!['habitName']!.type, SchemaType.string);
      expect(decl.parameters!.requiredProperties, contains('habitName'));
    });

    test('createHabitRoutine has habitNames array as required property', () {
      final tool = AiChatTools.buildTools();
      final decl = tool.functionDeclarations!
          .firstWhere((f) => f.name == AiChatTools.fnCreateHabitRoutine);

      expect(decl.parameters!.properties!.containsKey('habitNames'), isTrue);
      expect(decl.parameters!.properties!['habitNames']!.type, SchemaType.array);
      expect(decl.parameters!.properties!['habitNames']!.items!.type, SchemaType.string);
      expect(decl.parameters!.requiredProperties, contains('habitNames'));
    });

    test('completeHabit has habitName as required and isCompleted boolean', () {
      final tool = AiChatTools.buildTools();
      final decl = tool.functionDeclarations!
          .firstWhere((f) => f.name == AiChatTools.fnCompleteHabit);

      expect(decl.parameters!.properties!.containsKey('habitName'), isTrue);
      expect(decl.parameters!.properties!.containsKey('isCompleted'), isTrue);
      expect(decl.parameters!.properties!['isCompleted']!.type, SchemaType.boolean);
      expect(decl.parameters!.requiredProperties, contains('habitName'));
    });

    test('updateHabit requires oldName and newName', () {
      final tool = AiChatTools.buildTools();
      final decl = tool.functionDeclarations!
          .firstWhere((f) => f.name == AiChatTools.fnUpdateHabit);

      expect(decl.parameters!.properties!.containsKey('oldName'), isTrue);
      expect(decl.parameters!.properties!.containsKey('newName'), isTrue);
      expect(decl.parameters!.requiredProperties, containsAll(['oldName', 'newName']));
    });

    test('deleteHabit requires habitName', () {
      final tool = AiChatTools.buildTools();
      final decl = tool.functionDeclarations!
          .firstWhere((f) => f.name == AiChatTools.fnDeleteHabit);

      expect(decl.parameters!.properties!.containsKey('habitName'), isTrue);
      expect(decl.parameters!.requiredProperties, contains('habitName'));
    });

    test('scheduleHabitReminder requires habitName and time in HH:mm', () {
      final tool = AiChatTools.buildTools();
      final decl = tool.functionDeclarations!
          .firstWhere((f) => f.name == AiChatTools.fnScheduleHabitReminder);

      expect(decl.parameters!.properties!.containsKey('habitName'), isTrue);
      expect(decl.parameters!.properties!.containsKey('time'), isTrue);
      expect(decl.parameters!.requiredProperties, containsAll(['habitName', 'time']));
    });

    test('analyzeHabitPerformance has optional habitName and days', () {
      final tool = AiChatTools.buildTools();
      final decl = tool.functionDeclarations!
          .firstWhere((f) => f.name == AiChatTools.fnAnalyzeHabitPerformance);

      expect(decl.parameters!.properties!.containsKey('habitName'), isTrue);
      expect(decl.parameters!.properties!.containsKey('days'), isTrue);
      expect(decl.parameters!.properties!['days']!.type, SchemaType.integer);
    });
  });
}
