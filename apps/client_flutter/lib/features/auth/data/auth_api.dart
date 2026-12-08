import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'session_dto.dart';

class AuthApi {
  final Dio _dio;

  AuthApi(this._dio);

  Future<Map<String, dynamic>> register({
    required String fullName,
    String? email,
    String? phone,
    required String password,
    required bool acceptTerms,
  }) async {
    final response = await _dio.post(
      '/auth/register',
      data: {
        'full_name': fullName,
        'email': ?email,
        'phone': ?phone,
        'password': password,
        'accept_terms': acceptTerms,
      },
    );
    return (response.data as Map).cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
    required bool rememberMe,
  }) async {
    final response = await _dio.post(
      '/auth/login',
      data: {
        'identifier': identifier,
        'password': password,
        'remember_me': rememberMe,
      },
    );
    return (response.data as Map).cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> loginWithGoogle({
    required String idToken,
    required bool acceptTerms,
  }) async {
    final response = await _dio.post(
      '/auth/google',
      data: {'id_token': idToken, 'accept_terms': acceptTerms},
    );
    return (response.data as Map).cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> refresh(String refreshToken) async {
    final response = await _dio.post(
      '/auth/refresh',
      data: {'refresh_token': refreshToken},
    );
    return (response.data as Map).cast<String, dynamic>();
  }

  Future<void> logout(String refreshToken) async {
    await _dio.post('/auth/logout', data: {'refresh_token': refreshToken});
  }

  Future<Map<String, dynamic>> me() async {
    final response = await _dio.get('/users/me');
    return (response.data as Map).cast<String, dynamic>();
  }

  Future<List<UserSession>> listSessions() async {
    final response = await _dio.get('/users/me/sessions');
    final data = response.data;
    if (data is! List) {
      throw const FormatException('Réponse de sessions inattendue');
    }
    return data
        .map((item) {
          if (item is! Map) {
            throw const FormatException('Session invalide');
          }
          return UserSession.fromJson(Map<String, dynamic>.from(item));
        })
        .toList(growable: false);
  }

  Future<void> revokeSession(String sessionId) async {
    await _dio.delete('/users/me/sessions/${Uri.encodeComponent(sessionId)}');
  }

  Future<Uint8List> exportPersonalData() async {
    final response = await _dio.get(
      '/users/me/export',
      options: Options(
        responseType: ResponseType.bytes,
        headers: const {'Accept': 'application/json'},
      ),
    );
    final data = response.data;
    if (data is Uint8List) return data;
    if (data is List<int>) return Uint8List.fromList(data);
    throw StateError('Réponse d’export inattendue');
  }

  Future<Map<String, dynamic>> requestAccountDeletion() async {
    final response = await _dio.delete('/users/me');
    return (response.data as Map).cast<String, dynamic>();
  }

  Future<void> cancelAccountDeletion(String cancellationToken) async {
    await _dio.post(
      '/users/deletion/cancel',
      data: {'cancellation_token': cancellationToken},
    );
  }

  Future<Map<String, dynamic>> updateMe({
    String? fullName,
    String? email,
    String? phone,
    String? locale,
  }) async {
    final response = await _dio.patch(
      '/users/me',
      data: {
        'full_name': ?fullName,
        'email': ?email,
        'phone': ?phone,
        'locale': ?locale,
      },
    );
    return (response.data as Map).cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> requestEmailVerification() async {
    final response = await _dio.post('/auth/email/verification/request');
    return (response.data as Map).cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> confirmEmailVerification(String code) async {
    final response = await _dio.post(
      '/auth/email/verification/confirm',
      data: {'code': code},
    );
    return (response.data as Map).cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> forgotPassword(String identifier) async {
    final response = await _dio.post(
      '/auth/password/forgot',
      data: {'identifier': identifier},
    );
    return (response.data as Map).cast<String, dynamic>();
  }

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    await _dio.post(
      '/auth/password/reset',
      data: {'token': token, 'new_password': newPassword},
    );
  }
}
