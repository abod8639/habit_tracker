import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/app_logger.dart';

/// An HTTP client wrapper for Google Gemini API calls that captures
/// `thoughtSignature` from model responses (including SSE streams) and
/// injects them back into outgoing multi-turn function call requests.
///
/// Newer Gemini models (e.g., Gemini 3.x and 2.5 series) require
/// that any historical `functionCall` parts in subsequent turns retain
/// their original cryptographic `thoughtSignature`. Because `google_generative_ai`
/// v0.4.7 drops this field when deserializing `FunctionCall` into history,
/// this client restores the signature transparently at the HTTP boundary.
class GeminiThoughtSignaturePreservingClient extends http.BaseClient {
  final http.Client _inner;

  /// In-memory cache of captured thought signatures.
  /// Keys are stored by function call name, name without namespace,
  /// function call signature (`name:args`), and sequential order.
  final Map<String, String> _signaturesByCallName = {};
  final Map<String, String> _signaturesByCallKey = {};
  final List<String> _sequentialSignatures = [];

  GeminiThoughtSignaturePreservingClient([http.Client? inner])
      : _inner = inner ?? http.Client();

  /// Returns the number of cached thought signatures.
  int get cachedSignatureCount => _sequentialSignatures.length;

  /// Clears the cached thought signatures (useful when starting a completely fresh chat session).
  void clearSignatures() {
    _signaturesByCallName.clear();
    _signaturesByCallKey.clear();
    _sequentialSignatures.clear();
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    // Intercept outgoing POST requests to Google Generative Language endpoints
    if (request is http.Request &&
        request.url.host.contains('generativelanguage.googleapis.com') &&
        request.method == 'POST') {
      _injectThoughtSignaturesIntoRequest(request);
    }

    final response = await _inner.send(request);

    // Intercept incoming responses from Google Generative Language endpoints
    if (request.url.host.contains('generativelanguage.googleapis.com')) {
      return _interceptResponseStream(response);
    }

    return response;
  }

  /// Inspects the outgoing request payload, restores missing `thoughtSignature`
  /// fields on historical `functionCall` parts, and normalizes unsupported
  /// roles (e.g., converting legacy `role: 'function'` to `role: 'user'`).
  void _injectThoughtSignaturesIntoRequest(http.Request request) {
    try {
      final bodyString = request.body;
      final containsFunctionCall = bodyString.contains('functionCall');
      final containsFunctionRole = bodyString.contains('"role":"function"') ||
          bodyString.contains('"role": "function"') ||
          bodyString.contains("'role': 'function'");

      if (!containsFunctionCall && !containsFunctionRole) {
        return;
      }

      final dynamic decoded = jsonDecode(bodyString);
      if (decoded is! Map<String, dynamic>) {
        return;
      }

      final contents = decoded['contents'];
      if (contents is! List) {
        return;
      }

      bool modified = false;
      int sequentialIndex = 0;

      for (final content in contents) {
        if (content is! Map<String, dynamic>) continue;

        // Gemini API strictly requires message roles to be 'user' or 'model'.
        // Role 'function' is rejected by Gemini with:
        // "Role 'function' is not supported. Please use a valid role: user, model."
        if (content['role'] == 'function') {
          content['role'] = 'user';
          modified = true;
          AppLogger.info(
            'Normalized role "function" to "user" in request payload',
            tag: 'GeminiThoughtSignatureClient',
          );
        }

        final parts = content['parts'];
        if (parts is! List) continue;

        for (final part in parts) {
          if (part is! Map<String, dynamic>) continue;

          final functionCall = part['functionCall'];
          if (functionCall is Map<String, dynamic>) {
            final hasSignature = (part.containsKey('thoughtSignature') &&
                    part['thoughtSignature'] != null) ||
                (part.containsKey('thought_signature') &&
                    part['thought_signature'] != null);

            if (!hasSignature) {
              final rawName = functionCall['name']?.toString() ?? '';
              final unnamespacedName = rawName.contains(':')
                  ? rawName.split(':').last
                  : rawName;
              final args = functionCall['args'];
              final callKey = _buildCallKey(rawName, args);
              final unnamespacedCallKey = _buildCallKey(unnamespacedName, args);

              // 1. Try exact call key match (name + args)
              String? signature = _signaturesByCallKey[callKey] ??
                  _signaturesByCallKey[unnamespacedCallKey];

              // 2. Try by function name (raw and unnamespaced)
              signature ??= _signaturesByCallName[rawName] ??
                  _signaturesByCallName[unnamespacedName];

              // 3. Fallback to sequential signature order
              if (signature == null &&
                  sequentialIndex < _sequentialSignatures.length) {
                signature = _sequentialSignatures[sequentialIndex];
              }

              if (signature != null && signature.isNotEmpty) {
                part['thoughtSignature'] = signature;
                modified = true;
                AppLogger.info(
                  'Injected thoughtSignature for functionCall "$rawName" into request payload',
                  tag: 'GeminiThoughtSignatureClient',
                );
              }
            }

            sequentialIndex++;
          }
        }
      }

      if (modified) {
        final newBytes = utf8.encode(jsonEncode(decoded));
        request.bodyBytes = newBytes;
        request.headers['Content-Type'] = 'application/json';
        request.headers['content-length'] = '${newBytes.length}';
      }
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to inspect/inject thoughtSignature in request: $e',
        tag: 'GeminiThoughtSignatureClient',
        error: e,
        stackTrace: stack,
      );
    }
  }

  /// Intercepts the response byte stream, extracting any `thoughtSignature`
  /// fields returned alongside `functionCall` parts.
  http.StreamedResponse _interceptResponseStream(http.StreamedResponse response) {
    final originalStream = response.stream;
    final controller = StreamController<List<int>>();

    // Buffer to handle SSE data lines or JSON chunks across packet boundaries
    final stringBuffer = StringBuffer();

    originalStream.listen(
      (chunk) {
        // Pass through bytes immediately to downstream caller
        controller.add(chunk);

        // Process chunk for thought signatures
        try {
          final text = utf8.decode(chunk, allowMalformed: true);
          stringBuffer.write(text);

          final accumulated = stringBuffer.toString();
          if (accumulated.contains('\n')) {
            final lines = accumulated.split('\n');
            // Keep the last incomplete line in the buffer
            stringBuffer.clear();
            stringBuffer.write(lines.last);

            for (int i = 0; i < lines.length - 1; i++) {
              final line = lines[i].trim();
              if (line.isEmpty) continue;
              _parseLineForThoughtSignatures(line);
            }
          }
        } catch (e, stack) {
          AppLogger.warning(
            'Non-critical thoughtSignature chunk parsing error',
            tag: 'GeminiThoughtSignatureClient',
            error: e,
            stackTrace: stack,
          );
        }
      },
      onError: (err, stack) {
        controller.addError(err, stack);
      },
      onDone: () {
        try {
          final remaining = stringBuffer.toString().trim();
          if (remaining.isNotEmpty) {
            _parseLineForThoughtSignatures(remaining);
          }
        } catch (e, stack) {
          AppLogger.warning(
            'Non-critical trailing thoughtSignature parsing error',
            tag: 'GeminiThoughtSignatureClient',
            error: e,
            stackTrace: stack,
          );
        }
        controller.close();
      },
      cancelOnError: false,
    );

    return http.StreamedResponse(
      controller.stream,
      response.statusCode,
      contentLength: response.contentLength,
      request: response.request,
      headers: response.headers,
      isRedirect: response.isRedirect,
      persistentConnection: response.persistentConnection,
      reasonPhrase: response.reasonPhrase,
    );
  }

  /// Parses an individual SSE data line or JSON payload chunk to capture `thoughtSignature`.
  void _parseLineForThoughtSignatures(String line) {
    String jsonString = line;
    if (jsonString.startsWith('data: ')) {
      jsonString = jsonString.substring(6).trim();
    }

    if (!jsonString.startsWith('{') || !jsonString.endsWith('}')) {
      return;
    }

    try {
      final dynamic decoded = jsonDecode(jsonString);
      if (decoded is! Map<String, dynamic>) return;

      final candidates = decoded['candidates'];
      if (candidates is! List) return;

      for (final candidate in candidates) {
        if (candidate is! Map<String, dynamic>) continue;
        final content = candidate['content'];
        if (content is! Map<String, dynamic>) continue;
        final parts = content['parts'];
        if (parts is! List) continue;

        for (final part in parts) {
          if (part is! Map<String, dynamic>) continue;

          final signature = part['thoughtSignature']?.toString() ??
              part['thought_signature']?.toString() ??
              part['functionCall']?['thoughtSignature']?.toString() ??
              part['functionCall']?['thought_signature']?.toString();

          final functionCall = part['functionCall'];
          if (functionCall is Map<String, dynamic> &&
              signature != null &&
              signature.isNotEmpty) {
            final rawName = functionCall['name']?.toString() ?? '';
            final unnamespacedName = rawName.contains(':')
                ? rawName.split(':').last
                : rawName;
            final args = functionCall['args'];

            final callKey = _buildCallKey(rawName, args);
            final unnamespacedCallKey = _buildCallKey(unnamespacedName, args);

            _signaturesByCallKey[callKey] = signature;
            _signaturesByCallKey[unnamespacedCallKey] = signature;
            _signaturesByCallName[rawName] = signature;
            _signaturesByCallName[unnamespacedName] = signature;
            _sequentialSignatures.add(signature);

            AppLogger.info(
              'Captured thoughtSignature for functionCall "$rawName"',
              tag: 'GeminiThoughtSignatureClient',
            );
          }
        }
      }
    } catch (e, stack) {
      AppLogger.warning(
        'Ignoring JSON parse error on partial SSE chunk',
        tag: 'GeminiThoughtSignatureClient',
        error: e,
        stackTrace: stack,
      );
    }
  }

  String _buildCallKey(String name, dynamic args) {
    if (args == null) return name;
    try {
      return '$name:${jsonEncode(args)}';
    } catch (e, stack) {
      AppLogger.warning(
        'Failed to JSON-encode tool call args for signature key',
        tag: 'GeminiThoughtSignatureClient',
        error: e,
        stackTrace: stack,
      );
      return '$name:$args';
    }
  }

  @override
  void close() {
    clearSignatures();
    _inner.close();
  }
}
