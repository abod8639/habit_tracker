import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/core/config/app_config.dart';
import '../error/error_test_helpers.dart';

void main() {
  group('AppConfig validation & constants', () {
    test('validate() succeeds for default valid configuration', () {
      expect(() => AppConfig.validate(), returnsNormally);
    });

    test('appConfigProvider resolves cleanly without error', () {
      final container = createTestContainer();
      expect(() => container.read(appConfigProvider), returnsNormally);
    });
  });

  group('AppConfig environment variable resolution', () {
    tearDown(() {
      dotenv.clean();
    });

    test('getRequiredEnv throws StateError when dotenv is not initialized', () {
      dotenv.clean();
      expect(
        () => AppConfig.getRequiredEnv('ANY_KEY'),
        throwsA(isA<StateError>()),
      );
    });

    test('getRequiredEnv throws StateError when key is missing or empty', () {
      dotenv.loadFromString(envString: 'OTHER_KEY=123');
      expect(
        () => AppConfig.getRequiredEnv('MISSING_KEY'),
        throwsA(isA<StateError>()),
      );
    });

    test('getRequiredEnv returns trimmed value when key is present', () {
      dotenv.loadFromString(envString: 'GEMINI_API_KEY=  secret_key  ');
      expect(AppConfig.getRequiredEnv('GEMINI_API_KEY'), equals('secret_key'));
    });

    test('getOptionalEnv returns fallback when uninitialized or key missing', () {
      dotenv.clean();
      expect(AppConfig.getOptionalEnv('KEY', 'default_val'), equals('default_val'));

      dotenv.loadFromString(envString: 'OTHER=1');
      expect(AppConfig.getOptionalEnv('KEY', 'default_val'), equals('default_val'));
    });

    test('getOptionalEnv returns trimmed value when present', () {
      dotenv.loadFromString(envString: 'APP_ENV=  production  ');
      expect(AppConfig.getOptionalEnv('APP_ENV'), equals('production'));
    });
  });
}
