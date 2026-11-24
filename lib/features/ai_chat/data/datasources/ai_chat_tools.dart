import 'package:google_generative_ai/google_generative_ai.dart';

/// Defines callable functions/tools exposed to Gemini for dynamic context retrieval,
/// full-text search across past chats, and persistent long-term memory recording.
class AiChatTools {
  static const String fnGetHabitDetailedStats = 'getHabitDetailedStats';
  static const String fnSaveUserMemoryFact = 'saveUserMemoryFact';
  static const String fnSearchPastDiscussions = 'searchPastDiscussions';

  // Agentic Action Tools
  static const String fnCreateHabit = 'createHabit';
  static const String fnCreateHabitRoutine = 'createHabitRoutine';
  static const String fnCompleteHabit = 'completeHabit';
  static const String fnUpdateHabit = 'updateHabit';
  static const String fnDeleteHabit = 'deleteHabit';
  static const String fnScheduleHabitReminder = 'scheduleHabitReminder';
  static const String fnAnalyzeHabitPerformance = 'analyzeHabitPerformance';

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
        FunctionDeclaration(
          fnCreateHabit,
          'Creates a new habit in the user’s habit tracker when the user asks to start tracking a habit or agrees to an actionable suggestion.',
          Schema(
            SchemaType.object,
            properties: {
              'habitName': Schema(
                SchemaType.string,
                description: 'The concise name of the habit to create (e.g. "Read 20 minutes", "Drink 2L water").',
              ),
            },
            requiredProperties: ['habitName'],
          ),
        ),
        FunctionDeclaration(
          fnCreateHabitRoutine,
          'Creates multiple habits simultaneously to establish a complete routine (e.g. morning routine, study routine, workout routine).',
          Schema(
            SchemaType.object,
            properties: {
              'habitNames': Schema(
                SchemaType.array,
                items: Schema(SchemaType.string),
                description: 'List of habit names to create for the routine.',
              ),
              'routineName': Schema(
                SchemaType.string,
                description: 'Optional name of the routine (e.g., "Morning Routine").',
              ),
            },
            requiredProperties: ['habitNames'],
          ),
        ),
        FunctionDeclaration(
          fnCompleteHabit,
          'Marks a habit as completed (or uncompleted) for today when the user mentions having accomplished it.',
          Schema(
            SchemaType.object,
            properties: {
              'habitName': Schema(
                SchemaType.string,
                description: 'The name or keyword of the habit completed.',
              ),
              'isCompleted': Schema(
                SchemaType.boolean,
                description: 'True to mark completed (default), false to toggle back or uncomplete.',
              ),
            },
            requiredProperties: ['habitName'],
          ),
        ),
        FunctionDeclaration(
          fnUpdateHabit,
          'Renames or adjusts an existing habit (e.g., scaling it down to a 2-minute version to overcome friction or editing its name).',
          Schema(
            SchemaType.object,
            properties: {
              'oldName': Schema(
                SchemaType.string,
                description: 'The current name of the habit to update.',
              ),
              'newName': Schema(
                SchemaType.string,
                description: 'The new name for the habit.',
              ),
            },
            requiredProperties: ['oldName', 'newName'],
          ),
        ),
        FunctionDeclaration(
          fnDeleteHabit,
          'Deletes a habit. Triggers an on-screen confirmation dialog showing the habit name to confirm with the user before deletion.',
          Schema(
            SchemaType.object,
            properties: {
              'habitName': Schema(
                SchemaType.string,
                description: 'The name of the habit to delete.',
              ),
            },
            requiredProperties: ['habitName'],
          ),
        ),
        FunctionDeclaration(
          fnScheduleHabitReminder,
          'Schedules a daily notification reminder for a habit at a specified time.',
          Schema(
            SchemaType.object,
            properties: {
              'habitName': Schema(
                SchemaType.string,
                description: 'The name of the habit to remind the user about.',
              ),
              'time': Schema(
                SchemaType.string,
                description: 'The time in 24-hour HH:mm format (e.g., "08:30" or "20:00").',
              ),
            },
            requiredProperties: ['habitName', 'time'],
          ),
        ),
        FunctionDeclaration(
          fnAnalyzeHabitPerformance,
          'Performs deep behavioral analysis of habit performance, streaks, weekend/weekday drop-offs, and completion patterns.',
          Schema(
            SchemaType.object,
            properties: {
              'habitName': Schema(
                SchemaType.string,
                description: 'Optional specific habit name. If omitted, evaluates overall tracker performance.',
              ),
              'days': Schema(
                SchemaType.integer,
                description: 'Number of past days to analyze (default 30).',
              ),
            },
          ),
        ),
      ],
    );
  }
}
