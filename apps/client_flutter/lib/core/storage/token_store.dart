import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TokenStore {
  final FlutterSecureStorage _storage;

  TokenStore([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(encryptedSharedPreferences: true),
          );

  Future<String?> readAccessToken() => _storage.read(key: 'access_token');

  Future<String?> readRefreshToken() => _storage.read(key: 'refresh_token');
  Future<String?> readDeletionCancellationToken() =>
      _storage.read(key: 'account_deletion_cancellation_token');

  Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: 'access_token', value: accessToken);
    await _storage.write(key: 'refresh_token', value: refreshToken);
  }

  Future<void> clear() async {
    await _storage.delete(key: 'access_token');
    await _storage.delete(key: 'refresh_token');
  }

  Future<void> saveDeletionCancellationToken(String token) =>
      _storage.write(key: 'account_deletion_cancellation_token', value: token);

  Future<void> clearDeletionCancellationToken() =>
      _storage.delete(key: 'account_deletion_cancellation_token');
}

final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());
