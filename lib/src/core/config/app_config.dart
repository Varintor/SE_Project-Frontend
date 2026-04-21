class AppConfig {
  AppConfig({
    required this.appName,
    required this.apiBaseUrl,
    required this.healthCheckPath,
  });

  final String appName;
  final String apiBaseUrl;
  final String healthCheckPath;

  Uri get apiBaseUri => Uri.parse(apiBaseUrl);

  factory AppConfig.fromEnvironment() {
    return AppConfig(
      appName: 'SE Project Frontend',
      apiBaseUrl: _normalizeBaseUrl(
        const String.fromEnvironment(
          'API_BASE_URL',
          defaultValue: 'http://localhost:8080/api',
        ),
      ),
      healthCheckPath: _normalizePath(
        const String.fromEnvironment(
          'API_HEALTH_PATH',
          defaultValue: '/health',
        ),
      ),
    );
  }

  static String _normalizeBaseUrl(String value) {
    if (value.endsWith('/')) {
      return value.substring(0, value.length - 1);
    }

    return value;
  }

  static String _normalizePath(String value) {
    if (value.isEmpty || value == '/') {
      return '/';
    }

    return value.startsWith('/') ? value : '/$value';
  }
}
