import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String code;
  final String message;

  ApiException(this.code, this.message);

  @override
  String toString() => message;

  factory ApiException.fromDio(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      final code = data['code'] as String?;
      final message = data['message'] as String?;
      if (message != null && message.isNotEmpty) {
        return ApiException(code ?? 'SERVER', message);
      }
    }
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return ApiException('NETWORK', 'Connexion au serveur impossible');
    }
    return ApiException('SERVER', 'Une erreur est survenue. Réessayez.');
  }
}
