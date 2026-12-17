class AppConfig {
  AppConfig._();

  /// Demo mode is enabled by default so the mobile app runs without a server.
  /// Build production with --dart-define=DEMO_MODE=false.
  static const bool demoMode = bool.fromEnvironment('DEMO_MODE', defaultValue: true);
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://localhost/api/v1',
  );
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 25);
}
