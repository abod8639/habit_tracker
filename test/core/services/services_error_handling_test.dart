import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/services/analytics_service.dart';
import 'package:habit_tracker/core/services/gemini_service.dart';

void main() {
  group('AnalyticsService error resilience', () {
    test('Methods execute without throwing even when Firebase is not initialized', () async {
      final service = AnalyticsService();

      expect(() => service.logEvent('test_event'), returnsNormally);
      expect(() => service.logTap(10, 20, '/home'), returnsNormally);
      expect(() => service.logTimeSpent('/home', 30), returnsNormally);
      expect(() => service.logScreenView('HomeScreen'), returnsNormally);
      expect(() => service.logLogin('google'), returnsNormally);
      expect(() => service.logSignUp('google'), returnsNormally);
      expect(() => service.setUserId('user_123'), returnsNormally);
      expect(() => service.setUserProperty('tier', 'free'), returnsNormally);
    });
  });

  group('GeminiService error mapping & sanitization', () {
    test('sanitizeApiKey strips quotes, spaces, and env assignments', () {
      expect(GeminiService.sanitizeApiKey('  AIzaSyD_test  '), equals('AIzaSyD_test'));
      expect(GeminiService.sanitizeApiKey('"AIzaSyD_test"'), equals('AIzaSyD_test'));
      expect(GeminiService.sanitizeApiKey("'AIzaSyD_test'"), equals('AIzaSyD_test'));
      expect(GeminiService.sanitizeApiKey('GEMINI_API_KEY=AIzaSyD_test'), equals('AIzaSyD_test'));
    });

    test('getErrorMessage maps specific exceptions to localized strings safely', () {
      final keyMissing = ApiKeyMissingException();
      expect(GeminiService.getErrorMessage(keyMissing), isNotEmpty);

      final quota = GeminiQuotaException('Quota exceeded');
      expect(GeminiService.getErrorMessage(quota), isNotEmpty);

      final server = GeminiServerException('Server failed');
      expect(GeminiService.getErrorMessage(server), isNotEmpty);
    });

    test('isThoughtSignatureError detects missing thought_signature errors', () {
      expect(
        GeminiService.isThoughtSignatureError(
          Exception('Function call is missing a thought_signature in functionCall parts'),
        ),
        isTrue,
      );
      expect(
        GeminiService.isThoughtSignatureError(
          Exception('Missing thoughtSignature parameter'),
        ),
        isTrue,
      );
      expect(
        GeminiService.isThoughtSignatureError(Exception('Timeout occurred')),
        isFalse,
      );
    });

    test('isHighDemandError and isModelUnavailableError detect high demand / overloaded model errors', () {
      final highDemandError = Exception(
        'This model is currently experiencing high demand. Spikes in demand are usually temporary. Please try again later.',
      );
      expect(GeminiService.isHighDemandError(highDemandError), isTrue);
      expect(GeminiService.isModelUnavailableError(highDemandError), isTrue);

      expect(GeminiService.isHighDemandError(Exception('503 Service Unavailable')), isTrue);
      expect(GeminiService.isHighDemandError(Exception('Model is overloaded')), isTrue);
      expect(GeminiService.isHighDemandError(Exception('Network connection failed')), isFalse);
    });

    test('isModelUnavailableError detects not found and deprecated models', () {
      expect(
        GeminiService.isModelUnavailableError(Exception('models/gemini-1.5-flash is not found')),
        isTrue,
      );
      expect(
        GeminiService.isModelUnavailableError(Exception('404 Model deprecated')),
        isTrue,
      );
      expect(
        GeminiService.isModelUnavailableError(Exception('Socket closed')),
        isFalse,
      );
    });

    test('handleException preserves stack traces and wraps into typed GeminiException', () {
      final st = StackTrace.current;
      expect(
        () => GeminiService.handleException(
          const FormatException('Bad JSON output'),
          'generating text',
          st,
        ),
        throwsA(
          isA<GeminiInvalidResponseException>().having(
            (e) => e.stackTrace,
            'stackTrace',
            equals(st),
          ),
        ),
      );
    });
  });
}
