import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:habit_tracker/core/init/app_initializer.dart';
import '../utils/app_logger.dart';
import 'gemini_thought_signature_client.dart';

// ── CUSTOM GEMINI EXCEPTIONS ──────────────────────────────────────────────────
abstract class GeminiException implements Exception {
  final String message;
  final String? details;
  final Object? cause;
  final StackTrace? stackTrace;

  GeminiException(
    this.message, {
    this.details,
    this.cause,
    this.stackTrace,
  });

  @override
  String toString() => message;
}

class ApiKeyMissingException extends GeminiException {
  ApiKeyMissingException()
      : super('GEMINI_API_KEY is not defined in your environment (.env file).');
}

class GeminiInvalidResponseException extends GeminiException {
  GeminiInvalidResponseException(
    super.message, {
    super.details,
    super.cause,
    super.stackTrace,
  });
}

class GeminiQuotaException extends GeminiException {
  GeminiQuotaException(
    super.message, {
    super.details,
    super.cause,
    super.stackTrace,
  });
}

class GeminiServerException extends GeminiException {
  GeminiServerException(
    super.message, {
    super.details,
    super.cause,
    super.stackTrace,
  });
}

class GeminiUnknownException extends GeminiException {
  GeminiUnknownException(
    super.message, {
    super.details,
    super.cause,
    super.stackTrace,
  });
}

// ── GEMINI SERVICE ────────────────────────────────────────────────────────────
class GeminiService {
  final http.Client httpClient;
  GenerativeModel? _modelInstance;
  String? _lastApiKey;
  String? _lastModelName;

  static http.Client? _sharedHttpClient;
  static http.Client get sharedHttpClient =>
      _sharedHttpClient ??= GeminiThoughtSignaturePreservingClient();

  GeminiService({http.Client? httpClient})
      : httpClient = httpClient ?? sharedHttpClient;

  static const String defaultModelName = 'gemini-3.5-flash-lite';

  /// Ordered strictly by response speed (fastest, lowest latency models first)
  static const List<String> supportedCandidateModels = [
    'gemini-helium'
    'gemini-4-hydrogen',
    'gemini-3.5-flash-lite',
    'gemini-flash-lite-latest',
    'gemini-3-flash-preview',
    'gemini-3.5-flash',
    'gemini-3.8-flash',
    'gemini-3.7-flash',
    'gemini-3.6-flash',
    'gemini-flash-latest',
  ];

  /// Models known to be sunset or deprecated for new Gemini accounts
  static const List<String> deprecatedModels = [
    'gemini-helium'
    'gemini-2.5-flash-lite',
    'gemini-2.5-flash',
    'gemini-2.5-pro',
    'gemini-2.0-flash',
    'gemini-2.0-flash-lite',
    'gemini-1.5-flash',
    'gemini-1.5-pro',
  ];

  static String? _resolvedModelName;

  /// Backward-compatible alias for the active model name
  static String get modelName => effectiveModelName;

  /// Returns the dynamically resolved working model for the current API key
  static String get effectiveModelName {
    if (_resolvedModelName != null &&
        _resolvedModelName!.isNotEmpty &&
        !deprecatedModels.contains(_resolvedModelName)) {
      return _resolvedModelName!;
    }
    try {
      final savedModel = AppInitializer.settingsStorage.customGeminiModel;
      if (savedModel != null &&
          savedModel.trim().isNotEmpty &&
          !deprecatedModels.contains(savedModel.trim())) {
        _resolvedModelName = savedModel.trim();
        return _resolvedModelName!;
      }
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to read customGeminiModel from settings: $e',
        tag: 'GeminiService',
        error: e,
        stackTrace: stack,
      );
    }
    return defaultModelName;
  }

  /// Cleans and sanitizes raw API key strings (strips whitespace, quotes, prefixes)
  static String sanitizeApiKey(String rawKey) {
    var key = rawKey.trim();
    if (key.contains('=')) {
      key = key.split('=').last.trim();
    }
    if ((key.startsWith('"') && key.endsWith('"')) ||
        (key.startsWith("'") && key.endsWith("'"))) {
      key = key.substring(1, key.length - 1).trim();
    }
    return key;
  }

  static String get _apiKey {
    try {
      final customKey = AppInitializer.settingsStorage.customGeminiApiKey;
      if (customKey != null && customKey.trim().isNotEmpty) {
        return sanitizeApiKey(customKey);
      }
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to read customGeminiApiKey from settings: $e',
        tag: 'GeminiService',
        error: e,
        stackTrace: stack,
      );
    }

    const envKey = String.fromEnvironment('GEMINI_API_KEY');
    if (envKey.isNotEmpty) return sanitizeApiKey(envKey);

    if (dotenv.isInitialized) {
      final key = dotenv.env['GEMINI_API_KEY'] ?? '';
      return sanitizeApiKey(key);
    }
    return '';
  }

  /// Whether a custom user-defined API key is currently active
  static bool get hasCustomApiKey {
    try {
      final customKey = AppInitializer.settingsStorage.customGeminiApiKey;
      return customKey != null && customKey.trim().isNotEmpty;
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to check hasCustomApiKey from settings: $e',
        tag: 'GeminiService',
        error: e,
        stackTrace: stack,
      );
    }
    return false;
  }

  /// Returns the current active API key (or empty string)
  static String get currentApiKey => _apiKey;

  static void _saveResolvedModel(String model) {
    try {
      AppInitializer.settingsStorage.setCustomGeminiModel(model);
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to persist resolved model $model: $e',
        tag: 'GeminiService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  /// Resets in-memory cached model instance without wiping persistent storage
  static void resetModelInstance() {
    _resolvedModelName = null;
  }

  /// Explicitly clears the custom resolved model from persistent storage
  static void clearCustomModel() {
    _resolvedModelName = null;
    try {
      AppInitializer.settingsStorage.setCustomGeminiModel(null);
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to clear custom model from settings: $e',
        tag: 'GeminiService',
        error: e,
        stackTrace: stack,
      );
    }
  }

  /// Sets user-selected custom model and persists it to storage
  static void setCustomModel(String? model) {
    if (model == null || model.trim().isEmpty) {
      clearCustomModel();
    } else {
      _resolvedModelName = model.trim();
      _saveResolvedModel(model.trim());
    }
  }

  /// Validates whether an API key is valid and working with Gemini models.
  /// Dynamically detects the best supported model for this specific key.
  static Future<bool> validateApiKey(String apiKey) async {
    final cleaned = sanitizeApiKey(apiKey);
    if (cleaned.isEmpty) return false;

    final supportedFromApi = <String>[];
    try {
      final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models?key=$cleaned',
      );
      final response = await http
          .get(url, headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 7));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded.containsKey('models')) {
          final modelsList = decoded['models'] as List<dynamic>? ?? [];
          for (final item in modelsList) {
            if (item is Map<String, dynamic>) {
              final name = (item['name'] as String? ?? '').replaceFirst(
                'models/',
                '',
              );
              final methods =
                  (item['supportedGenerationMethods'] as List<dynamic>? ?? [])
                      .map((e) => e.toString())
                      .toList();
              if (methods.contains('generateContent') &&
                  !deprecatedModels.contains(name)) {
                supportedFromApi.add(name);
              }
            }
          }
        }
      } else if (response.statusCode == 400 || response.statusCode == 403) {
        return false;
      }
    } catch (e, stack) {
      AppLogger.warning(
        'Model discovery API request failed, falling back to direct candidate probing',
        tag: 'GeminiService',
        error: e,
        stackTrace: stack,
      );
    }

    final probeList = <String>[];
    for (final candidate in supportedCandidateModels) {
      if (supportedFromApi.isEmpty || supportedFromApi.contains(candidate)) {
        probeList.add(candidate);
      }
    }
    for (final model in supportedFromApi) {
      if (!probeList.contains(model)) {
        probeList.add(model);
      }
    }
    if (probeList.isEmpty) {
      probeList.addAll(supportedCandidateModels);
    }

    for (final candidate in probeList) {
      try {
        final model = GenerativeModel(
          model: candidate,
          apiKey: cleaned,
          httpClient: sharedHttpClient,
        );
        final countResult = await model
            .countTokens([
              Content.text('test'),
            ])
            .timeout(const Duration(seconds: 4));

        if (countResult.totalTokens > 0) {
          _resolvedModelName = candidate;
          _saveResolvedModel(candidate);
          return true;
        }
      } catch (e) {
        final errStr = e.toString().toLowerCase();
        if (errStr.contains('api key not valid') ||
            errStr.contains('api_key_invalid')) {
          return false;
        }
      }
    }

    if (supportedFromApi.isNotEmpty) {
      final selected = supportedFromApi.firstWhere(
        (m) => supportedCandidateModels.contains(m),
        orElse: () => defaultModelName,
      );
      _resolvedModelName = selected;
      _saveResolvedModel(selected);
      return true;
    }

    return false;
  }

  /// Whether an API key is configured and present
  static bool get hasValidKey => currentApiKey.isNotEmpty;

  /// Checks if the current active API key is valid and operational.
  static Future<bool> isCurrentKeyValid({bool forceValidate = false}) async {
    final key = currentApiKey;
    if (key.isEmpty) return false;
    if (!forceValidate) return true;
    return validateApiKey(key);
  }

  /// Creates a configured [GenerativeModel] instance with the current active API key.
  GenerativeModel createModel({
    String? model,
    GenerationConfig? generationConfig,
    Content? systemInstruction,
  }) {
    final apiKey = _apiKey;
    if (apiKey.isEmpty) {
      throw ApiKeyMissingException();
    }
    return GenerativeModel(
      model: model ?? effectiveModelName,
      apiKey: apiKey,
      httpClient: httpClient,
      generationConfig: generationConfig,
      systemInstruction: systemInstruction,
    );
  }

  /// Lazy getter for standard GenerativeModel instance
  GenerativeModel get _model {
    final apiKey = _apiKey;
    if (apiKey.isEmpty) {
      throw ApiKeyMissingException();
    }

    final targetModel = effectiveModelName;

    if (_modelInstance != null &&
        _lastApiKey == apiKey &&
        _lastModelName == targetModel) {
      return _modelInstance!;
    }

    _lastApiKey = apiKey;
    _lastModelName = targetModel;
    _modelInstance = GenerativeModel(
      model: targetModel,
      apiKey: apiKey,
      httpClient: httpClient,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
      ),
    );
    return _modelInstance!;
  }

  /// Checks whether an exception indicates a missing or invalid thought_signature error.
  static bool isThoughtSignatureError(Object e) {
    final msg = e.toString().toLowerCase();
    return msg.contains('thought_signature') ||
        msg.contains('thoughtsignature') ||
        msg.contains('thought signature');
  }

  /// Checks whether an exception indicates a temporary high-demand / overload condition.
  static bool isHighDemandError(Object e) {
    final msg = e.toString().toLowerCase();
    return msg.contains('high demand') ||
        msg.contains('spikes in demand') ||
        msg.contains('overloaded') ||
        msg.contains('503') ||
        msg.contains('temporarily unavailable') ||
        msg.contains('service unavailable');
  }

  /// Checks whether an exception indicates the model is unavailable, deprecated, or experiencing high demand.
  static bool isModelUnavailableError(Object e) {
    final msg = e.toString().toLowerCase();
    return msg.contains('not found') ||
        msg.contains('not supported') ||
        msg.contains('404') ||
        msg.contains('is not found') ||
        msg.contains('no longer available') ||
        msg.contains('not available to new users') ||
        msg.contains('not available') ||
        msg.contains('high demand') ||
        msg.contains('spikes in demand') ||
        msg.contains('overloaded') ||
        msg.contains('503') ||
        msg.contains('service unavailable') ||
        msg.contains('temporarily unavailable') ||
        msg.contains('resource exhausted') ||
        msg.contains('resource_exhausted') ||
        msg.contains('rate limit') ||
        msg.contains('deprecated');
  }

  /// Automatically tries each alternative candidate model until one succeeds.
  static Future<String?> trySwitchToWorkingModel({String? apiKey}) async {
    final currentKey = apiKey ?? _apiKey;
    if (currentKey.isEmpty) return null;

    for (final candidate in supportedCandidateModels) {
      if (candidate == effectiveModelName) continue;
      try {
        final testModel = GenerativeModel(
          model: candidate,
          apiKey: currentKey,
          httpClient: sharedHttpClient,
        );
        final result = await testModel
            .countTokens([
              Content.text('test'),
            ])
            .timeout(const Duration(seconds: 4));
        if (result.totalTokens > 0) {
          _resolvedModelName = candidate;
          _saveResolvedModel(candidate);
          resetModelInstance();
          return candidate;
        }
      } catch (e) {
        if (!isModelUnavailableError(e)) {
          // Fallback probe
        }
      }
    }

    for (final candidate in supportedCandidateModels) {
      if (candidate != effectiveModelName) {
        _resolvedModelName = candidate;
        _saveResolvedModel(candidate);
        resetModelInstance();
        return candidate;
      }
    }
    return null;
  }

  /// Evaluates an image using Gemini and extracts distinct habits/tasks.
  Future<List<String>> extractHabitsFromImage(XFile imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final prompt = TextPart(
        'You are an expert habit coach and productivity analyst.\n'
        'Role: You are a professional daily habit and task extractor.\n'
        'Task: Analyze the provided image (handwritten list, schedule, or diet plan) and extract all habits/tasks.\n'
        'Strict Formatting Rules:\n'
        '1. Output ONLY a valid JSON array of strings: ["Category: Emoji Task", "Category: Emoji Task"].\n'
        '2. NO markdown blocks (e.g., no ```json), NO introductory text.\n'
        '3. For grouped items (like under "Breakfast" or "Lunch"), prefix each task with the group name followed by a colon.\n'
        '4. Add a relevant emoji at the beginning of the task text (after the colon if there is a category).\n'
        '   Example: ["Breakfast: 🍳 3 eggs", "Lunch: 🍗 Chicken thighs", "Dinner: 🥩 Beef", "💊 Creatine"]\n'
        '5. Keep each string very short (2-5 words) and actionable.\n'
        '6. If an item is alone without a category, just list its name with an emoji.\n'
        '7. Maintain the original language of the image (Arabic or English).\n'
        '8. Avoid duplicates: If multiple words mean the same thing, output only one.',
      );

      final imagePart = DataPart(imageFile.mimeType ?? 'image/jpeg', bytes);

      GenerateContentResponse response;
      try {
        response = await _model.generateContent([
          Content.multi([prompt, imagePart]),
        ]);
      } catch (e) {
        if (isModelUnavailableError(e)) {
          final switchedModel = await trySwitchToWorkingModel();
          if (switchedModel != null) {
            response = await _model.generateContent([
              Content.multi([prompt, imagePart]),
            ]);
          } else {
            rethrow;
          }
        } else {
          rethrow;
        }
      }

      if (response.text == null || response.text!.isEmpty) {
        throw GeminiInvalidResponseException(
          'No response was generated by the AI.',
        );
      }

      String cleanedText = response.text!.trim();
      if (cleanedText.startsWith('```json')) {
        cleanedText = cleanedText.replaceFirst('```json\n', '');
      } else if (cleanedText.startsWith('```')) {
        cleanedText = cleanedText.replaceFirst('```\n', '');
      }
      if (cleanedText.endsWith('```')) {
        cleanedText = cleanedText.substring(0, cleanedText.length - 3).trim();
      }

      final decoded = jsonDecode(cleanedText);
      if (decoded is! List) {
        throw GeminiInvalidResponseException(
          'Expected a JSON list of habits/tasks.',
        );
      }

      return decoded.map((e) => e.toString()).toList();
    } catch (e, stack) {
      _handleException(e, 'extracting habits from image', stack);
    }
  }

  /// Starts a new chat session with an optional system instruction, history, and tools.
  ChatSession startChat({
    String? systemInstruction,
    List<Content>? history,
    List<Tool>? tools,
  }) {
    try {
      final apiKey = _apiKey;
      if (apiKey.isEmpty) {
        throw ApiKeyMissingException();
      }

      final chatModel = GenerativeModel(
        model: effectiveModelName,
        apiKey: apiKey,
        httpClient: httpClient,
        generationConfig: GenerationConfig(
          temperature: 0.7,
        ),
        systemInstruction: systemInstruction != null
            ? Content.system(systemInstruction)
            : null,
        tools: tools,
      );

      return chatModel.startChat(history: history);
    } catch (e, stack) {
      _handleException(e, 'starting chat session', stack);
    }
  }

  /// Summarizes older chat messages into a concise context paragraph.
  Future<String?> summarizeConversation(String conversationText) async {
    try {
      final apiKey = _apiKey;
      if (apiKey.isEmpty) return null;

      final model = GenerativeModel(
        model: effectiveModelName,
        apiKey: apiKey,
        httpClient: httpClient,
        generationConfig: GenerationConfig(temperature: 0.2),
      );

      final prompt =
          'Summarize the following habit coaching conversation into a concise bullet-point summary (2-4 lines) capturing user goals, challenges, habit progress, and key advice. Maintain the user language (Arabic/English):\n\n$conversationText';
      final response = await model.generateContent([Content.text(prompt)]);
      return response.text?.trim();
    } catch (e, stack) {
      AppLogger.warning(
        'Conversation summarization failed',
        tag: 'GeminiService',
        error: e,
        stackTrace: stack,
      );
      return null;
    }
  }

  /// Converts any exception into a user-friendly localized error message.
  static String getErrorMessage(Object e) {
    if (e is ApiKeyMissingException) {
      try {
        return S.current.geminiApiKeyError;
      } catch (_) {
        return 'GEMINI_API_KEY is not defined. Please configure it in settings.';
      }
    }
    if (e is GeminiQuotaException) {
      try {
        return S.current.geminiQuotaExceeded;
      } catch (_) {
        return 'AI service rate limit exceeded. Please try again shortly.';
      }
    }
    if (e is GeminiServerException) {
      try {
        return S.current.geminiServerError;
      } catch (_) {
        return 'AI server encountered an error. Please try again.';
      }
    }
    if (e is GeminiException) {
      return e.message;
    }
    if (isHighDemandError(e)) {
      return 'The AI service is currently experiencing high demand. Please try again in a moment.';
    }
    if (isThoughtSignatureError(e)) {
      return 'AI reasoning synchronization failed during tool execution. Please retry.';
    }
    if (e is GenerativeAIException) {
      final msg = e.message.toLowerCase();
      if (isHighDemandError(e)) {
      return 'The AI service is currently experiencing high demand. Please try again in a moment.';
    }
    if (isThoughtSignatureError(e)) {
        return 'AI reasoning synchronization failed during tool execution. Please retry.';
      }
      if (msg.contains('quota') ||
          msg.contains('limit') ||
          msg.contains('429')) {
        try {
          return S.current.geminiQuotaExceeded;
        } catch (_) {
          return 'AI service rate limit exceeded. Please try again shortly.';
        }
      }
      if (msg.contains('api key') ||
          msg.contains('invalid') ||
          msg.contains('400')) {
        try {
          return S.current.geminiApiKeyError;
        } catch (_) {
          return 'Invalid or missing API key configuration.';
        }
      }
      try {
        return S.current.geminiServerError;
      } catch (_) {
        return 'AI server encountered an error. Please try again.';
      }
    }
    try {
      return S.current.unexpectedError;
    } catch (_) {
      return 'An unexpected error occurred.';
    }
  }

  /// Centralized exception analyzer mapping errors to custom GeminiExceptions.
  static Never handleException(Object e, String action, [StackTrace? stackTrace]) {
    final st = stackTrace ?? StackTrace.current;
    if (e is GeminiException) {
      Error.throwWithStackTrace(e, st);
    }

    if (e is FormatException) {
      Error.throwWithStackTrace(
        GeminiInvalidResponseException(
          'Failed to parse the AI response format during $action.',
          details: e.toString(),
          cause: e,
          stackTrace: st,
        ),
        st,
      );
    }

    if (e is GenerativeAIException) {
      final errorMsg = e.message.toLowerCase();
      if (isHighDemandError(e)) {
        Error.throwWithStackTrace(
          GeminiServerException(
            'The AI service is currently experiencing high demand during $action. Please retry.',
            details: e.message,
            cause: e,
            stackTrace: st,
          ),
          st,
        );
      } else if (isThoughtSignatureError(e)) {
        Error.throwWithStackTrace(
          GeminiServerException(
            'Missing thought_signature in tool call during $action.',
            details: e.message,
            cause: e,
            stackTrace: st,
          ),
          st,
        );
      } else if (errorMsg.contains('quota') ||
          errorMsg.contains('limit') ||
          errorMsg.contains('429')) {
        Error.throwWithStackTrace(
          GeminiQuotaException(
            'API rate limit exceeded. Please try again later.',
            details: e.message,
            cause: e,
            stackTrace: st,
          ),
          st,
        );
      } else if (errorMsg.contains('api key') ||
          errorMsg.contains('invalid') ||
          errorMsg.contains('400')) {
        Error.throwWithStackTrace(
          GeminiServerException(
            'Invalid or missing API key configuration.',
            details: e.message,
            cause: e,
            stackTrace: st,
          ),
          st,
        );
      } else {
        Error.throwWithStackTrace(
          GeminiServerException(
            'Gemini server returned an error during $action.',
            details: e.message,
            cause: e,
            stackTrace: st,
          ),
          st,
        );
      }
    }

    Error.throwWithStackTrace(
      GeminiUnknownException(
        'An unexpected error occurred while $action.',
        details: e.toString(),
        cause: e,
        stackTrace: st,
      ),
      st,
    );
  }

  Never _handleException(Object e, String action, [StackTrace? stackTrace]) =>
      handleException(e, action, stackTrace);
}
