import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/token_store.dart';

/// Interceptor auth avec refresh silencieux single-flight
/// (QueuedInterceptor sérialise les 401 simultanés).
class AuthInterceptor extends QueuedInterceptor {
  final Dio _dio;
  final TokenStore _store;
  final void Function() _onSessionExpired;

  AuthInterceptor(this._dio, this._store, this._onSessionExpired);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (!options.path.contains('/auth/')) {
      final token = await _store.readAccessToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final isAuthRoute = err.requestOptions.path.contains('/auth/');
    if (err.response?.statusCode != 401 || isAuthRoute) {
      handler.next(err);
      return;
    }
    try {
      final refreshToken = await _store.readRefreshToken();
      if (refreshToken == null) {
        _signOut();
        handler.next(err);
        return;
      }
      final accessToken = await _refresh(refreshToken);
      final response = await _retry(err.requestOptions, accessToken);
      handler.resolve(response);
    } catch (_) {
      _signOut();
      handler.next(err);
    }
  }

  Future<String> _refresh(String refreshToken) async {
    final bare = Dio(BaseOptions(
      baseUrl: AppConfig.apiUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
    ));
    final response = await bare.post('/auth/refresh', data: {
      'refresh_token': refreshToken,
    });
    final data = response.data as Map<String, dynamic>;
    final accessToken = data['access_token'] as String;
    await _store.save(
      accessToken: accessToken,
      refreshToken: data['refresh_token'] as String,
    );
    return accessToken;
  }

  Future<Response<dynamic>> _retry(RequestOptions options, String accessToken) {
    options.headers['Authorization'] = 'Bearer $accessToken';
    return _dio.fetch(options);
  }

  void _signOut() {
    _store.clear();
    _onSessionExpired();
  }
}
