import 'package:flutter_test/flutter_test.dart';
import 'package:aurqythguard/core/config/app_config.dart';

void main() {
  group('AppConfig.validateReleaseConfig', () {
    test('rejects demo mode in release builds', () {
      expect(
        () => AppConfig.validateReleaseConfig(
          demoMode: true,
          apiBaseUrl: 'https://api.example.com/api/v1',
          releaseBuild: true,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('allows demo mode in development builds', () {
      expect(
        () => AppConfig.validateReleaseConfig(
          demoMode: true,
          apiBaseUrl: 'http://localhost/api/v1',
          releaseBuild: false,
        ),
        returnsNormally,
      );
    });

    test('validates HTTPS API configuration for release builds', () {
      expect(
        () => AppConfig.validateReleaseConfig(
          demoMode: false,
          apiBaseUrl: 'https://api.example.com/api/v1',
          releaseBuild: true,
        ),
        returnsNormally,
      );
    });

    test('rejects localhost API configuration in release builds', () {
      expect(
        () => AppConfig.validateReleaseConfig(
          demoMode: false,
          apiBaseUrl: 'https://localhost/api/v1',
          releaseBuild: true,
        ),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('AppConfig.validateApiBaseUrl', () {
    test('rejects insecure HTTP in release builds', () {
      expect(
        () => AppConfig.validateApiBaseUrl('http://api.example.com/api/v1', releaseBuild: true),
        throwsA(isA<StateError>()),
      );
    });

    test('allows local HTTP during development', () {
      expect(
        () => AppConfig.validateApiBaseUrl('http://127.0.0.1:5080/api/v1', releaseBuild: false),
        returnsNormally,
      );
    });

    test('rejects relative or malformed endpoints', () {
      expect(
        () => AppConfig.validateApiBaseUrl('/api/v1', releaseBuild: false),
        throwsA(isA<StateError>()),
      );
    });
  });
}
