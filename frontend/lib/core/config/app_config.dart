class AppConfig {
  const AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  static bool get isMockMode => apiBaseUrl.isEmpty;

  static const Duration assessmentValidity = Duration(days: 7);
}
