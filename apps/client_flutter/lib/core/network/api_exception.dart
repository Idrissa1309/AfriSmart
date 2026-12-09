import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String code;
  final String message;

  ApiException(this.code, this.message);

  @override
  String toString() => message;

  factory ApiException.fromDio(DioException e) {
    if (e.type == DioExceptionType.badCertificate) {
      return ApiException(
        'TLS_CONFIGURATION',
        'La connexion sécurisée au serveur a échoué.',
      );
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return ApiException(
        'TIMEOUT',
        'Le serveur met trop de temps à répondre.',
      );
    }

    final statusCode = e.response?.statusCode;
    if (statusCode == 502 || statusCode == 503 || statusCode == 504) {
      return ApiException(
        'API_UNAVAILABLE',
        'Le service est temporairement indisponible.',
      );
    }

    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      final code = data['code'] as String?;
      final message = data['message'] as String?;
      if (message != null && message.isNotEmpty) {
        return ApiException(code ?? 'SERVER', message);
      }
    }
    if (e.type == DioExceptionType.connectionError) {
      return ApiException('NETWORK', 'Connexion au serveur impossible');
    }
    return ApiException('SERVER', 'Une erreur est survenue. Réessayez.');
  }
}
