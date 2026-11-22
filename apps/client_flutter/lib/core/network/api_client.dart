import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../storage/token_store.dart';
import '../../features/auth/providers/auth_controller.dart';
import 'auth_interceptor.dart';

final apiClientProvider = Provider<Dio>((ref) {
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
  return dio;
});
