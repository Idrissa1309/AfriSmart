import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:afri_smart/core/network/api_exception.dart';

DioException _error({
  DioExceptionType type = DioExceptionType.unknown,
  int? statusCode,
}) {
  final request = RequestOptions(path: '/auth/login');
  return DioException(
    requestOptions: request,
    type: type,
    response: statusCode == null
        ? null
        : Response(
            requestOptions: request,
            statusCode: statusCode,
            data: {'code': 'SERVER', 'message': 'internal diagnostic'},
          ),
  );
}

void main() {
  test('classifies connection failures without exposing transport details', () {
    final exception = ApiException.fromDio(
      _error(type: DioExceptionType.connectionError),
    );

    expect(exception.code, 'NETWORK');
    expect(exception.message, 'Connexion au serveur impossible');
  });

  test('classifies all timeout stages for a retryable response', () {
    for (final type in [
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
    ]) {
      expect(ApiException.fromDio(_error(type: type)).code, 'TIMEOUT');
    }
  });

  test(
    'classifies gateway/service outages without returning response body',
    () {
      for (final status in [502, 503, 504]) {
        final exception = ApiException.fromDio(_error(statusCode: status));

        expect(exception.code, 'API_UNAVAILABLE');
        expect(exception.message, isNot(contains('internal diagnostic')));
      }
    },
  );

  test('classifies TLS certificate failures as configuration errors', () {
    expect(
      ApiException.fromDio(_error(type: DioExceptionType.badCertificate)).code,
      'TLS_CONFIGURATION',
    );
  });
}
