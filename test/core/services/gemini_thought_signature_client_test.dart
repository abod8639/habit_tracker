import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:habit_tracker/core/services/gemini_thought_signature_client.dart';

class _MockHttpInnerClient extends http.BaseClient {
  http.Request? lastSentRequest;
  List<int> responseBytes;
  final Map<String, String> responseHeaders;

  _MockHttpInnerClient({
    this.responseBytes = const [],
    this.responseHeaders = const {'content-type': 'application/json'},
  });

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request is http.Request) {
      lastSentRequest = request;
    }
    return http.StreamedResponse(
      Stream.value(responseBytes),
      200,
      headers: responseHeaders,
    );
  }
}

void main() {
  group('GeminiThoughtSignaturePreservingClient', () {
    test('captures thoughtSignature from SSE response chunks and injects into follow-up request', () async {
      // 1. Simulate server response for tool call turn with thoughtSignature
      final sseChunk = 'data: {"candidates":[{"content":{"parts":[{"thoughtSignature":"test_sig_12345","functionCall":{"name":"completeHabit","args":{"habitName":"Exercise"}}}],"role":"model"}}]}\n\n';
      final inner = _MockHttpInnerClient(
        responseBytes: utf8.encode(sseChunk),
        responseHeaders: {'content-type': 'text/event-stream'},
      );

      final client = GeminiThoughtSignaturePreservingClient(inner);

      // Make initial streaming request
      final request1 = http.Request(
        'POST',
        Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:streamGenerateContent?alt=sse'),
      )..body = jsonEncode({
          'contents': [
            {'role': 'user', 'parts': [{'text': 'Complete my habit'}]}
          ]
        });

      final streamedResponse = await client.send(request1);
      final responseBody = await streamedResponse.stream.bytesToString();
      expect(responseBody, contains('test_sig_12345'));
      expect(client.cachedSignatureCount, equals(1));

      // 2. Simulate next turn where google_generative_ai sends history with functionCall WITHOUT thoughtSignature
      final request2 = http.Request(
        'POST',
        Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:streamGenerateContent?alt=sse'),
      )..body = jsonEncode({
          'contents': [
            {'role': 'user', 'parts': [{'text': 'Complete my habit'}]},
            {
              'role': 'model',
              'parts': [
                {
                  'functionCall': {
                    'name': 'completeHabit',
                    'args': {'habitName': 'Exercise'},
                  }
                }
              ]
            },
            {
              'role': 'function',
              'parts': [
                {
                  'functionResponse': {
                    'name': 'completeHabit',
                    'response': {'success': true},
                  }
                }
              ]
            }
          ]
        });

      await client.send(request2);

      // Verify that the outgoing request payload was intercepted and thoughtSignature was injected
      expect(inner.lastSentRequest, isNotNull);
      final sentBody = jsonDecode(inner.lastSentRequest!.body) as Map<String, dynamic>;
      final modelContent = (sentBody['contents'] as List)[1] as Map<String, dynamic>;
      final functionCallPart = (modelContent['parts'] as List)[0] as Map<String, dynamic>;

      expect(functionCallPart['thoughtSignature'], equals('test_sig_12345'));
      expect(inner.lastSentRequest!.headers['Content-Type'], contains('application/json'));

      // Verify that legacy role 'function' was normalized to 'user' for Gemini API compatibility
      final functionContent = (sentBody['contents'] as List)[2] as Map<String, dynamic>;
      expect(functionContent['role'], equals('user'));
    });

    test('normalizes legacy role "function" to "user" even without cached signatures', () async {
      final inner = _MockHttpInnerClient();
      final client = GeminiThoughtSignaturePreservingClient(inner);

      final req = http.Request(
        'POST',
        Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:streamGenerateContent'),
      )..body = jsonEncode({
          'contents': [
            {
              'role': 'user',
              'parts': [{'text': 'Hello'}],
            },
            {
              'role': 'function',
              'parts': [
                {
                  'functionResponse': {
                    'name': 'completeHabit',
                    'response': {'success': true},
                  }
                }
              ],
            }
          ]
        });

      await client.send(req);

      final sentBody = jsonDecode(inner.lastSentRequest!.body) as Map<String, dynamic>;
      final contents = sentBody['contents'] as List;
      expect((contents[1] as Map<String, dynamic>)['role'], equals('user'));
    });

    test('handles unnamespaced vs default_api namespace correctly', () async {
      final sseChunk = 'data: {"candidates":[{"content":{"parts":[{"thoughtSignature":"crypto_token_xyz","functionCall":{"name":"default_api:completeHabit","args":{"id":42}}}],"role":"model"}}]}\n\n';
      final inner = _MockHttpInnerClient(
        responseBytes: utf8.encode(sseChunk),
      );

      final client = GeminiThoughtSignaturePreservingClient(inner);

      final req1 = http.Request(
        'POST',
        Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash:streamGenerateContent'),
      )..body = jsonEncode({'contents': []});
      final res1 = await client.send(req1);
      await res1.stream.drain();

      // Send request where function call name is just "completeHabit" (without default_api:)
      final req2 = http.Request(
        'POST',
        Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash:streamGenerateContent'),
      )..body = jsonEncode({
          'contents': [
            {
              'role': 'model',
              'parts': [
                {
                  'functionCall': {
                    'name': 'completeHabit',
                    'args': {'id': 42},
                  }
                }
              ]
            }
          ]
        });

      await client.send(req2);

      final sentBody = jsonDecode(inner.lastSentRequest!.body) as Map<String, dynamic>;
      final part = ((sentBody['contents'] as List)[0] as Map<String, dynamic>)['parts'][0];
      expect(part['thoughtSignature'], equals('crypto_token_xyz'));
    });

    test('clearSignatures resets all stored signatures', () async {
      final sseChunk = 'data: {"candidates":[{"content":{"parts":[{"thoughtSignature":"sig_to_clear","functionCall":{"name":"testTool","args":{}}}],"role":"model"}}]}\n\n';
      final inner = _MockHttpInnerClient(responseBytes: utf8.encode(sseChunk));
      final client = GeminiThoughtSignaturePreservingClient(inner);

      final req1 = http.Request(
        'POST',
        Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5:stream'),
      )..body = '{}';
      final res = await client.send(req1);
      await res.stream.drain();
      expect(client.cachedSignatureCount, equals(1));

      client.clearSignatures();
      expect(client.cachedSignatureCount, equals(0));
    });

    test('does not modify non-Gemini requests', () async {
      final inner = _MockHttpInnerClient();
      final client = GeminiThoughtSignaturePreservingClient(inner);

      final req = http.Request('POST', Uri.parse('https://example.com/api'))
        ..body = jsonEncode({'key': 'value'});

      await client.send(req);
      expect(inner.lastSentRequest!.body, equals(jsonEncode({'key': 'value'})));
    });
  });
}
