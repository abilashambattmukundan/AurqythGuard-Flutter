import 'package:flutter_test/flutter_test.dart';
import 'package:aurqythguard/core/config/app_config.dart';

void main() {
  group('AppConfig.validateApiBaseUrl', () {
    test('accepts a configured HTTPS production endpoint', () {
      expect(() => AppConfig.validateApiBaseUrl('https://api.example.com/api/v1', releaseBuild: true), returnsNormally);
    });
    test('rejects localhost in release builds', () {
      expect(() => AppConfig.validateApiBaseUrl('https://localhost/api/v1', releaseBuild: true), throwsA(isA<StateError>()));
    });
    test('rejects insecure HTTP in release builds', () {
      expect(() => AppConfig.validateApiBaseUrl('http://api.example.com/api/v1', releaseBuild: true), throwsA(isA<StateError>()));
    });
    test('allows local HTTP during development', () {
      expect(() => AppConfig.validateApiBaseUrl('http://127.0.0.1:5080/api/v1', releaseBuild: false), returnsNormally);
    });
    test('rejects relative or malformed endpoints', () {
      expect(() => AppConfig.validateApiBaseUrl('/api/v1', releaseBuild: false), throwsA(isA<StateError>()));
    });
  });
}
