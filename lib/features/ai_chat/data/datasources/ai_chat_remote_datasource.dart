import 'dart:async';
import 'package:google_generative_ai/google_generative_ai.dart'
    hide ServerException;
import 'package:habit_tracker/core/error/exceptions.dart';
import 'package:habit_tracker/core/services/gemini_service.dart';
import 'package:habit_tracker/core/services/gemini_thought_signature_client.dart';
import 'package:habit_tracker/core/utils/app_logger.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../domain/repositories/ai_chat_repository.dart';
import 'ai_chat_payload_processor.dart';
import 'ai_chat_tools.dart';

abstract class AiChatRemoteDataSource {
  /// Starts or resets the active chat session with system instruction, history, and tools.
  void startChatSession({
    required String systemInstruction,
    required List<ChatMessageEntity> history,
    ToolHandler? toolHandler,
  });

  /// Streams chunks of the AI's response for a given user message with timeout protection.
  Stream<String> sendMessageStream(String message);
}

/// Dedicated remote AI service for AI Chat utilizing Gemini with timeout guards and tool calling support.
class AiChatRemoteDataSourceImpl implements AiChatRemoteDataSource {
  final GeminiService geminiService;
  ChatSession? _chatSession;
  String? _lastSystemInstruction;
  List<ChatMessageEntity> _lastHistory = const [];
  ToolHandler? _toolHandler;

  /// Explicit timeout duration for streaming operations to prevent infinite UI freezing.
  static const Duration streamTimeout = Duration(seconds: 30);

  AiChatRemoteDataSourceImpl({required this.geminiService});

  @override
  void startChatSession({
    required String systemInstruction,
    required List<ChatMessageEntity> history,
    ToolHandler? toolHandler,
  }) {
    _lastSystemInstruction = systemInstruction;
    _lastHistory = List.from(history);
    _toolHandler = toolHandler;

    final client = geminiService.httpClient;
    if (client is GeminiThoughtSignaturePreservingClient) {
      client.clearSignatures();
    }

    final validHistory = history
        .where((msg) => !msg.hasError && msg.text.trim().isNotEmpty)
        .map((msg) {
      if (msg.isUser) {
        return Content.text(msg.text);
      } else {
        return Content.model([TextPart(msg.text)]);
      }
    }).toList();

    _chatSession = geminiService.startChat(
      systemInstruction: systemInstruction,
      history: validHistory,
      tools: [AiChatTools.buildTools()],
    );
  }

  @override
  Stream<String> sendMessageStream(String message) async* {
    if (_chatSession == null && _lastSystemInstruction != null) {
      startChatSession(
        systemInstruction: _lastSystemInstruction!,
        history: _lastHistory,
        toolHandler: _toolHandler,
      );
    }

    if (_chatSession == null) {
      throw const ServerException(
        'Chat session is not initialized. Please check API key.',
      );
    }

    try {
      yield* _streamWithToolHandling(Content.text(message));
    } catch (e) {
      if (GeminiService.isModelUnavailableError(e) ||
          GeminiService.isThoughtSignatureError(e)) {
        if (GeminiService.isHighDemandError(e)) {
          await Future<void>.delayed(const Duration(milliseconds: 600));
        }

        final newModel = await GeminiService.trySwitchToWorkingModel();
        if (newModel != null && _lastSystemInstruction != null) {
          AppLogger.info(
            'Model high-demand or error detected. Switched active model to "$newModel" and retrying...',
            tag: 'AiChatRemoteDataSource',
          );
          startChatSession(
            systemInstruction: _lastSystemInstruction!,
            history: _lastHistory,
            toolHandler: _toolHandler,
          );
          yield* _streamWithToolHandling(Content.text(message));
          return;
        }
      }
      rethrow;
    }
  }

  Stream<String> _streamWithToolHandling(
    Content content, {
    int depth = 0,
  }) async* {
    if (depth > 3) return; // Prevent infinite tool recursion loops

    final responseStream = _chatSession!
        .sendMessageStream(content)
        .timeout(
          streamTimeout,
          onTimeout: (sink) {
            sink.addError(
              const TimeoutAppException(
                'Streaming response timed out. Please check your connection.',
              ),
            );
          },
        );

    final accumulatedCalls = <FunctionCall>[];

    await for (final chunk in responseStream) {
      if (chunk.functionCalls.isNotEmpty) {
        accumulatedCalls.addAll(chunk.functionCalls);
      }

      final chunkText = chunk.text;
      if (chunkText != null && chunkText.isNotEmpty) {
        final processed = await AiChatPayloadProcessor.processMarkdown(
          chunkText,
        );
        if (processed.isNotEmpty) {
          yield processed;
        }
      }
    }

    // Execute functions if requested by model and stream continuation
    if (accumulatedCalls.isNotEmpty && _toolHandler != null) {
      final functionResponses = <FunctionResponse>[];
      for (final call in accumulatedCalls) {
        try {
          final result = await _toolHandler!(call.name, call.args);
          functionResponses.add(FunctionResponse(call.name, result));
        } catch (err) {
          functionResponses.add(
            FunctionResponse(call.name, {'error': err.toString()}),
          );
        }
      }

      if (functionResponses.isNotEmpty) {
        yield* _streamWithToolHandling(
          Content('user', functionResponses),
          depth: depth + 1,
        );
      }
    }
  }
}
