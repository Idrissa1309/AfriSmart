import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/dto.dart';
import 'auth_repository_provider.dart';

class SessionRestoreFailure implements Exception {
  final Object cause;

  const SessionRestoreFailure(this.cause);
}

/// État d'authentification global : `AsyncValue<UserAccount?>`.
/// - build() : restaure la session au démarrage (refresh silencieux) ;
/// - login/register/logout : transitions explicites ;
/// - forceLogout() : expiration de session côté interceptor.
class AuthController extends AsyncNotifier<UserAccount?> {
  @override
  FutureOr<UserAccount?> build() async {
    try {
      return await ref.watch(authRepositoryProvider).restoreSession();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(SessionRestoreFailure(error), stackTrace);
    }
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

  Future<void> loginWithGoogle({
    required String idToken,
    required bool acceptTerms,
  }) async {
    state = const AsyncLoading();
    final repository = ref.read(authRepositoryProvider);
    state = await AsyncValue.guard(
      () => repository.loginWithGoogle(
        idToken: idToken,
        acceptTerms: acceptTerms,
      ),
    );
  }

  Future<void> updateProfile({
    String? fullName,
    String? email,
    String? phone,
    String? locale,
  }) async {
    if (state.value == null) return;
    final updated = await ref
        .read(authRepositoryProvider)
        .updateProfile(
          fullName: fullName,
          email: email,
          phone: phone,
          locale: locale,
        );
    state = AsyncData(updated);
  }

  Future<Uint8List> exportPersonalData() {
    return ref.read(authRepositoryProvider).exportPersonalData();
  }

  Future<Map<String, dynamic>> requestAccountDeletion() async {
    return ref.read(authRepositoryProvider).requestAccountDeletion();
  }

  Future<String?> readDeletionCancellationToken() =>
      ref.read(authRepositoryProvider).readDeletionCancellationToken();

  Future<void> cancelAccountDeletion(String cancellationToken) async {
    await ref
        .read(authRepositoryProvider)
        .cancelAccountDeletion(cancellationToken);
  }

  Future<String?> requestEmailVerification() {
    return ref.read(authRepositoryProvider).requestEmailVerification();
  }

  Future<void> confirmEmailVerification(String code) async {
    final updated = await ref
        .read(authRepositoryProvider)
        .confirmEmailVerification(code);
    state = AsyncData(updated);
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
