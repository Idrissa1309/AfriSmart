class AppConfig {
  static const apiUrl = String.fromEnvironment(
    'AFRISMART_API_URL',
    defaultValue: 'http://localhost:8000/api/v1',
  );
}
