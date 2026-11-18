import 'package:google_generative_ai/google_generative_ai.dart';

/// Defines callable functions/tools exposed to Gemini for dynamic context retrieval,
/// full-text search across past chats, and persistent long-term memory recording.
class AiChatTools {
  static const String fnGetHabitDetailedStats = 'getHabitDetailedStats';
  static const String fnSaveUserMemoryFact = 'saveUserMemoryFact';
  static const String fnSearchPastDiscussions = 'searchPastDiscussions';

  static Tool buildTools() {
    return Tool(
      functionDeclarations: [
        FunctionDeclaration(
          fnGetHabitDetailedStats,
          'Queries detailed habit statistics, completion logs, and streak metrics from the local database on-demand.',
          Schema(
            SchemaType.object,
            properties: {
              'habitName': Schema(
                SchemaType.string,
                description:
                    'Name or keyword of the specific habit (optional; if omitted, returns all habits).',
              ),
              'days': Schema(
                SchemaType.integer,
                description: 'Number of past days to evaluate (default 30).',
              ),
            },
          ),
        ),
        FunctionDeclaration(
          fnSaveUserMemoryFact,
          'Permanently records an important personal constraint, medical condition, work schedule, or personal goal mentioned by the user so the coach never forgets it.',
          Schema(
            SchemaType.object,
            properties: {
              'category': Schema(
                SchemaType.string,
                description:
                    'Must be one of: "constraint" (injuries, physical limits), "preference", "goal", or "schedule".',
              ),
              'fact': Schema(
                SchemaType.string,
                description:
                    'Concise summary of the fact to store in long-term memory.',
              ),
            },
            requiredProperties: ['category', 'fact'],
          ),
        ),
        FunctionDeclaration(
          fnSearchPastDiscussions,
          'Searches local chat history using full-text search to recall what was discussed earlier about a topic, habit, or challenge.',
          Schema(
            SchemaType.object,
            properties: {
              'query': Schema(
                SchemaType.string,
                description:
                    'The keyword or topic to search for in past messages.',
              ),
            },
            requiredProperties: ['query'],
          ),
        ),
      ],
    );
  }
}
