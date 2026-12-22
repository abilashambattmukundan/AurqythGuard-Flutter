import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  /// Demo mode must be explicitly enabled for local sample data.
  static const bool demoMode = bool.fromEnvironment('DEMO_MODE', defaultValue: false);
  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'https://localhost/api/v1');
  static const String firebaseApiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const String firebaseAppId = String.fromEnvironment('FIREBASE_APP_ID');
  static const String firebaseMessagingSenderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const String firebaseProjectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const String firebaseIosBundleId = String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID');
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 25);

  static void validateRuntimeConfig() {
    validateReleaseConfig(
      demoMode: demoMode,
      apiBaseUrl: apiBaseUrl,
      releaseBuild: kReleaseMode,
    );
  }

  /// Keeps demo mode available for local development but never for release artifacts.
  @visibleForTesting
  static void validateReleaseConfig({
    required bool demoMode,
    required String apiBaseUrl,
    required bool releaseBuild,
  }) {
    if (releaseBuild && demoMode) {
      throw StateError('Demo mode is forbidden in release builds. Build with --dart-define=DEMO_MODE=false.');
    }
    if (demoMode) return;
    validateApiBaseUrl(apiBaseUrl, releaseBuild: releaseBuild);
  }

  @visibleForTesting
  static void validateApiBaseUrl(String value, {required bool releaseBuild}) {
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      throw StateError('API_BASE_URL must be an absolute HTTP(S) URL.');
    }
    if (releaseBuild &&
        (uri.scheme != 'https' || uri.host == 'localhost' ||
         uri.host == '127.0.0.1' || uri.host == '0.0.0.0' ||
         uri.host.endsWith('.invalid'))) {
      throw StateError('Release builds require a real HTTPS API_BASE_URL. Configure it with --dart-define=API_BASE_URL=...');
    }
  }
}
