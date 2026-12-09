import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:afri_smart/core/network/api_exception.dart';
import 'package:afri_smart/core/storage/token_store.dart';
import 'package:afri_smart/features/auth/data/auth_api.dart';
import 'package:afri_smart/features/auth/data/auth_repository.dart';

class _MemTokenStore extends TokenStore {
  final Map<String, String?> values = {};

  _MemTokenStore() : super();

  @override
  Future<String?> readAccessToken() async => values['access_token'];

  @override
  Future<String?> readRefreshToken() async => values['refresh_token'];

  @override
  Future<String?> readSessionId() async => values['session_id'];

  @override
  Future<void> save({
    required String accessToken,
    required String refreshToken,
    String? sessionId,
  }) async {
    values['access_token'] = accessToken;
    values['refresh_token'] = refreshToken;
    values['session_id'] = sessionId;
  }

  @override
  Future<void> clear() async {
    values['access_token'] = null;
    values['refresh_token'] = null;
    values['session_id'] = null;
  }

  @override
  Future<String?> readDeletionCancellationToken() async =>
      values['account_deletion_cancellation_token'];

  @override
  Future<void> saveDeletionCancellationToken(String token) async {
    values['account_deletion_cancellation_token'] = token;
  }

  @override
  Future<void> clearDeletionCancellationToken() async {
    values['account_deletion_cancellation_token'] = null;
  }
}

class _StubAdapter implements HttpClientAdapter {
  final Map<String, (int, Object?)> routes;
  final bool failConnection;
  final List<(String, Map<String, dynamic>)> requests = [];

  _StubAdapter(this.routes, {this.failConnection = false});

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = requestStream == null
        ? null
        : await utf8.decoder.bind(requestStream).join();
    requests.add((
      '${options.method} ${options.uri.path}',
      body == null || body.isEmpty ? <String, dynamic>{} : jsonDecode(body),
    ));
    if (failConnection) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    }
    final match = routes['${options.method} ${options.uri.path}'];
    if (match == null) {
      return ResponseBody.fromString(
        '{"code":"NOT_FOUND"}',
        404,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode(match.$2),
      match.$1,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

const _tokensV1 = {
  'access_token': 'access-v1',
  'refresh_token': 'refresh-v1',
  'session_id': 'sess-1',
};

const _tokensV2 = {
  'access_token': 'access-v2',
  'refresh_token': 'refresh-v2',
  'session_id': 'sess-1',
};

const _userJson = {
  'id': 'b17ec96b-2f4e-5c31-9a4d-8f5d1a2b3c4e',
  'full_name': 'Moussa Diop',
  'email': 'moussa@example.sn',
  'phone': null,
  'locale': 'fr',
  'status': 'active',
  'roles': ['user'],
  'created_at': '2026-01-01T00:00:00Z',
};

AuthRepository _repository(TokenStore store, _StubAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test'))
    ..httpClientAdapter = adapter;
  return AuthRepository(AuthApi(dio), store);
}

void main() {
  test('login sauvegarde les tokens puis charge le profil', () async {
    final adapter = _StubAdapter({
      'POST /auth/login': (200, _tokensV1),
      'GET /users/me': (200, _userJson),
    });
    final store = _MemTokenStore();
    final repository = _repository(store, adapter);

    final user = await repository.login(
      identifier: 'moussa@example.sn',
      password: 'Passw0rd!2026',
      rememberMe: true,
    );

    expect(user.fullName, 'Moussa Diop');
    expect(store.values['access_token'], 'access-v1');
    expect(store.values['refresh_token'], 'refresh-v1');
    expect(store.values['session_id'], 'sess-1');
    expect(adapter.requests.any((r) => r.$1 == 'POST /auth/login'), isTrue);
    expect(adapter.requests.firstWhere((r) => r.$1 == 'POST /auth/login').$2, {
      'identifier': 'moussa@example.sn',
      'password': 'Passw0rd!2026',
      'remember_me': true,
    });
  });

  test(
    'restoreSession restaure la session et applique la rotation des tokens',
    () async {
      final adapter = _StubAdapter({
        'POST /auth/refresh': (200, _tokensV2),
        'GET /users/me': (200, _userJson),
      });
      final store = _MemTokenStore();
      await store.save(accessToken: 'access-v1', refreshToken: 'refresh-v1');
      final repository = _repository(store, adapter);

      final user = await repository.restoreSession();

      expect(user?.fullName, 'Moussa Diop');
      expect(store.values['access_token'], 'access-v2');
      expect(store.values['refresh_token'], 'refresh-v2');
      expect(store.values['session_id'], 'sess-1');
    },
  );

  test(
    'restoreSession efface les tokens quand le refresh est refusé',
    () async {
      final adapter = _StubAdapter({
        'POST /auth/refresh': (401, {'code': 'AUTH', 'message': 'invalide'}),
      });
      final store = _MemTokenStore();
      await store.save(accessToken: 'access-v1', refreshToken: 'refresh-v1');
      final repository = _repository(store, adapter);

      final user = await repository.restoreSession();

      expect(user, isNull);
      expect(store.values['access_token'], isNull);
      expect(store.values['refresh_token'], isNull);
    },
  );

  test(
    'restoreSession conserve les tokens si le serveur est indisponible',
    () async {
      final adapter = _StubAdapter({}, failConnection: true);
      final store = _MemTokenStore();
      await store.save(accessToken: 'access-v1', refreshToken: 'refresh-v1');
      final repository = _repository(store, adapter);

      await expectLater(
        repository.restoreSession(),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'NETWORK')),
      );

      expect(store.values['access_token'], 'access-v1');
      expect(store.values['refresh_token'], 'refresh-v1');
    },
  );

  test(
    'restoreSession conserve les tokens renouvelés si le profil est indisponible',
    () async {
      final adapter = _StubAdapter({
        'POST /auth/refresh': (200, _tokensV2),
        'GET /users/me': (503, {'code': 'SERVER', 'message': 'indisponible'}),
      });
      final store = _MemTokenStore();
      await store.save(accessToken: 'access-v1', refreshToken: 'refresh-v1');
      final repository = _repository(store, adapter);

      await expectLater(
        repository.restoreSession(),
        throwsA(
          isA<ApiException>().having((e) => e.code, 'code', 'API_UNAVAILABLE'),
        ),
      );

      expect(store.values['access_token'], 'access-v2');
      expect(store.values['refresh_token'], 'refresh-v2');
    },
  );

  test('restoreSession sans token stocké ne contacte pas le serveur', () async {
    final adapter = _StubAdapter({});
    final repository = _repository(_MemTokenStore(), adapter);

    final user = await repository.restoreSession();

    expect(user, isNull);
    expect(adapter.requests, isEmpty);
  });

  test('logout efface les tokens même si le serveur est injoignable', () async {
    final adapter = _StubAdapter({
      'POST /auth/logout': (500, {'code': 'SERVER'}),
    });
    final store = _MemTokenStore();
    await store.save(accessToken: 'access-v1', refreshToken: 'refresh-v1');
    final repository = _repository(store, adapter);

    await repository.logout();

    expect(store.values['access_token'], isNull);
    expect(store.values['refresh_token'], isNull);
    expect(store.values['session_id'], isNull);
  });

  test('liste les sessions actives et révoque une autre session', () async {
    final adapter = _StubAdapter({
      'GET /users/me/sessions': (
        200,
        [
          {
            'id': 'sess-other',
            'device_info': 'Firefox sur Linux',
            'remember_me': true,
            'expires_at': '2099-01-02T00:00:00Z',
            'revoked_at': null,
            'created_at': '2026-01-01T00:00:00Z',
          },
        ],
      ),
      'DELETE /users/me/sessions/sess-other': (204, {}),
    });
    final repository = _repository(_MemTokenStore(), adapter);

    final sessions = await repository.listSessions();
    await repository.revokeSession('sess-other');

    expect(sessions, hasLength(1));
    expect(sessions.single.id, 'sess-other');
    expect(sessions.single.deviceInfo, 'Firefox sur Linux');
    expect(sessions.single.rememberMe, isTrue);
    expect(
      adapter.requests.map((request) => request.$1),
      containsAll([
        'GET /users/me/sessions',
        'DELETE /users/me/sessions/sess-other',
      ]),
    );
  });

  test(
    'la demande de suppression conserve le code et efface la session locale',
    () async {
      final adapter = _StubAdapter({
        'DELETE /users/me': (
          202,
          {
            'cancellation_token': 'one-time-code',
            'purge_at': '2026-12-14T12:00:00Z',
            'cancellation_email_sent': true,
          },
        ),
      });
      final store = _MemTokenStore();
      await store.save(accessToken: 'access-v1', refreshToken: 'refresh-v1');
      final repository = _repository(store, adapter);

      final result = await repository.requestAccountDeletion();

      expect(result['cancellation_email_sent'], isTrue);
      expect(
        store.values['account_deletion_cancellation_token'],
        'one-time-code',
      );
      expect(store.values['access_token'], isNull);
      expect(store.values['refresh_token'], isNull);
    },
  );

  test('annuler la suppression efface le code local après succès', () async {
    final adapter = _StubAdapter({'POST /users/deletion/cancel': (204, {})});
    final store = _MemTokenStore()
      ..values['account_deletion_cancellation_token'] = 'one-time-code';
    final repository = _repository(store, adapter);

    await repository.cancelAccountDeletion('one-time-code');

    expect(store.values['account_deletion_cancellation_token'], isNull);
    expect(adapter.requests.single.$1, 'POST /users/deletion/cancel');
    expect(adapter.requests.single.$2, {'cancellation_token': 'one-time-code'});
  });

  test('login en échec lève ApiException et ne sauvegarde rien', () async {
    final adapter = _StubAdapter({
      'POST /auth/login': (
        401,
        {'code': 'AUTH', 'message': 'Identifiants invalides'},
      ),
    });
    final store = _MemTokenStore();
    final repository = _repository(store, adapter);

    await expectLater(
      repository.login(
        identifier: 'moussa@example.sn',
        password: 'Mauvais!123',
        rememberMe: false,
      ),
      throwsA(
        isA<ApiException>()
            .having((e) => e.code, 'code', 'AUTH')
            .having((e) => e.message, 'message', 'Identifiants invalides'),
      ),
    );
    expect(store.values['access_token'], isNull);
    expect(store.values['refresh_token'], isNull);
  });

  test(
    'register distingue un échec de connexion après création du compte',
    () async {
      final adapter = _StubAdapter({
        'POST /auth/register': (201, _userJson),
        'POST /auth/login': (
          503,
          {'code': 'SERVER', 'message': 'indisponible'},
        ),
      });
      final repository = _repository(_MemTokenStore(), adapter);

      await expectLater(
        repository.register(
          fullName: 'Moussa Diop',
          identifier: 'moussa@example.sn',
          password: 'Passw0rd!2026',
          acceptTerms: true,
        ),
        throwsA(
          isA<AccountCreatedLoginFailure>().having(
            (failure) => failure.cause.message,
            'cause.message',
            'Le service est temporairement indisponible.',
          ),
        ),
      );

      expect(adapter.requests.map((request) => request.$1), [
        'POST /auth/register',
        'POST /auth/login',
      ]);
    },
  );
}
