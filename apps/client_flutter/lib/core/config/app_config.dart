import 'package:flutter/foundation.dart';

class AppConfigurationException implements Exception {
  const AppConfigurationException();
}

class AppConfig {
  static const _apiUrl = String.fromEnvironment('AFRISMART_API_URL');
  static const googleOAuthClientId = String.fromEnvironment(
    'GOOGLE_OAUTH_CLIENT_ID',
  );

  static bool get googleOAuthEnabled => googleOAuthClientId.trim().isNotEmpty;

  static String get apiUrl {
    if (_apiUrl.isEmpty) {
      throw const AppConfigurationException();
    }

    final uri = Uri.tryParse(_apiUrl);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      throw const AppConfigurationException();
    }
    if (!const ['http', 'https'].contains(uri.scheme) ||
        (kReleaseMode && uri.scheme != 'https')) {
      throw const AppConfigurationException();
    }
    return _apiUrl;
  }
}
