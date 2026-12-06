import 'package:flutter/foundation.dart';

class AppConfig {
  static const _apiUrl = String.fromEnvironment('AFRISMART_API_URL');
  static const googleOAuthClientId = String.fromEnvironment(
    'GOOGLE_OAUTH_CLIENT_ID',
  );

  static bool get googleOAuthEnabled => googleOAuthClientId.trim().isNotEmpty;

  static String get apiUrl {
    if (_apiUrl.isEmpty) {
      throw StateError(
        'AFRISMART_API_URL is required; set it with --dart-define.',
      );
    }

    final uri = Uri.tryParse(_apiUrl);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      throw StateError('AFRISMART_API_URL must be an absolute HTTP(S) URL.');
    }
    if (!const ['http', 'https'].contains(uri.scheme) ||
        (kReleaseMode && uri.scheme != 'https')) {
      throw StateError(
        'AFRISMART_API_URL must use HTTPS in release builds and HTTP(S) otherwise.',
      );
    }
    return _apiUrl;
  }
}
