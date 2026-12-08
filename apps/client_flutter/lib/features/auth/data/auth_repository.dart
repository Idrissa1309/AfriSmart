import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/storage/token_store.dart';
import 'auth_api.dart';
import 'dto.dart';
import 'session_dto.dart';

class AccountCreatedLoginFailure implements Exception {
  final ApiException cause;

  const AccountCreatedLoginFailure(this.cause);
}

class AuthRepository {
  final AuthApi _api;
  final TokenStore _store;

  AuthRepository(this._api, this._store);

  Future<UserAccount?> restoreSession() async {
    final refreshToken = await _store.readRefreshToken();
    if (refreshToken == null) return null;

    late final Map<String, dynamic> tokens;
    try {
      tokens = await _api.refresh(refreshToken);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _store.clear();
        return null;
      }
      throw ApiException.fromDio(e);
    }

    await _store.save(
      accessToken: tokens['access_token'] as String,
      refreshToken: tokens['refresh_token'] as String,
      sessionId: tokens['session_id'] as String?,
    );
    try {
      return await _fetchMe();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _store.clear();
        return null;
      }
      throw ApiException.fromDio(e);
    }
  }

  Future<UserAccount> login({
    required String identifier,
    required String password,
    required bool rememberMe,
  }) async {
    try {
      final tokens = await _api.login(
        identifier: identifier,
        password: password,
        rememberMe: rememberMe,
      );
      await _store.save(
        accessToken: tokens['access_token'] as String,
        refreshToken: tokens['refresh_token'] as String,
        sessionId: tokens['session_id'] as String?,
      );
      return await _fetchMe();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<UserAccount> loginWithGoogle({
    required String idToken,
    required bool acceptTerms,
  }) async {
    try {
      final tokens = await _api.loginWithGoogle(
        idToken: idToken,
        acceptTerms: acceptTerms,
      );
      await _store.save(
        accessToken: tokens['access_token'] as String,
        refreshToken: tokens['refresh_token'] as String,
        sessionId: tokens['session_id'] as String?,
      );
      return await _fetchMe();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<UserAccount> register({
    required String fullName,
    required String identifier,
    required String password,
    required bool acceptTerms,
  }) async {
    final isEmail = identifier.contains('@');
    try {
      await _api.register(
        fullName: fullName,
        email: isEmail ? identifier : null,
        phone: isEmail ? null : identifier,
        password: password,
        acceptTerms: acceptTerms,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }

    try {
      return await login(
        identifier: identifier,
        password: password,
        rememberMe: false,
      );
    } on ApiException catch (e, stackTrace) {
      Error.throwWithStackTrace(AccountCreatedLoginFailure(e), stackTrace);
    }
  }

  Future<void> logout() async {
    final refreshToken = await _store.readRefreshToken();
    if (refreshToken != null) {
      try {
        await _api.logout(refreshToken);
      } on DioException {
        // La session locale est effacée même si le serveur est injoignable.
      }
    }
    await _store.clear();
  }

  Future<UserAccount> updateProfile({
    String? fullName,
    String? email,
    String? phone,
    String? locale,
  }) async {
    try {
      final data = await _api.updateMe(
        fullName: fullName,
        email: email,
        phone: phone,
        locale: locale,
      );
      return UserAccount.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Uint8List> exportPersonalData() async {
    try {
      return await _api.exportPersonalData();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<UserSession>> listSessions() async {
    try {
      return await _api.listSessions();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> revokeSession(String sessionId) async {
    try {
      await _api.revokeSession(sessionId);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<String?> readCurrentSessionId() => _store.readSessionId();

  Future<Map<String, dynamic>> requestAccountDeletion() async {
    try {
      final result = await _api.requestAccountDeletion();
      await _store.saveDeletionCancellationToken(
        result['cancellation_token'] as String,
      );
      await _store.clear();
      return result;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<String?> readDeletionCancellationToken() =>
      _store.readDeletionCancellationToken();

  Future<void> cancelAccountDeletion(String cancellationToken) async {
    try {
      await _api.cancelAccountDeletion(cancellationToken);
      await _store.clearDeletionCancellationToken();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<String?> requestEmailVerification() async {
    try {
      final data = await _api.requestEmailVerification();
      return data['dev_code'] as String?;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<UserAccount> confirmEmailVerification(String code) async {
    try {
      final data = await _api.confirmEmailVerification(code);
      return UserAccount.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<({String message, String? devToken})> forgotPassword(
    String identifier,
  ) async {
    try {
      final data = await _api.forgotPassword(identifier);
      return (
        message: data['message'] as String? ?? '',
        devToken: data['dev_token'] as String?,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      await _api.resetPassword(token: token, newPassword: newPassword);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<UserAccount> _fetchMe() async {
    final data = await _api.me();
    return UserAccount.fromJson(data);
  }
}
