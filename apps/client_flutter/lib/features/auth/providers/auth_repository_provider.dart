import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/auth_interceptor.dart';
import '../../../core/storage/token_store.dart';
import '../data/auth_api.dart';
import '../data/auth_repository.dart';
import 'auth_controller.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: AppConfig.apiUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
    headers: {'Accept-Language': 'fr'},
  ));
  dio.interceptors.add(AuthInterceptor(
    dio,
    ref.watch(tokenStoreProvider),
    () => ref.read(authControllerProvider.notifier).forceLogout(),
  ));
  return AuthRepository(AuthApi(dio), ref.watch(tokenStoreProvider));
});
