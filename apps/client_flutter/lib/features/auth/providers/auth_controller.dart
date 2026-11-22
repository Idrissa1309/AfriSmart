import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/dto.dart';
import 'auth_repository_provider.dart';

/// État d'authentification global : `AsyncValue<UserAccount?>`.
/// - build() : restaure la session au démarrage (refresh silencieux) ;
/// - login/register/logout : transitions explicites ;
/// - forceLogout() : expiration de session côté interceptor.
class AuthController extends AsyncNotifier<UserAccount?> {
  @override
  FutureOr<UserAccount?> build() {
    return ref.watch(authRepositoryProvider).restoreSession();
  }

  Future<void> login({
    required String identifier,
    required String password,
    required bool rememberMe,
  }) async {
    state = const AsyncLoading();
    final repository = ref.read(authRepositoryProvider);
    state = await AsyncValue.guard(
      () => repository.login(
        identifier: identifier,
        password: password,
        rememberMe: rememberMe,
      ),
    );
  }

  Future<void> register({
    required String fullName,
    required String identifier,
    required String password,
    required bool acceptTerms,
  }) async {
    state = const AsyncLoading();
    final repository = ref.read(authRepositoryProvider);
    state = await AsyncValue.guard(
      () => repository.register(
        fullName: fullName,
        identifier: identifier,
        password: password,
        acceptTerms: acceptTerms,
      ),
    );
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }

  void forceLogout() {
    state = const AsyncData(null);
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, UserAccount?>(AuthController.new);
