import 'package:dio/dio.dart';

import '../../auth/data/dto.dart';

class AdminApi {
  final Dio _dio;

  AdminApi(this._dio);

  Future<List<UserAccount>> listUsers({
    String? q,
    int limit = 50,
    int offset = 0,
  }) async {
    final response = await _dio.get('/users', queryParameters: {
      'q': ?q,
      'limit': limit,
      'offset': offset,
    });
    return (response.data as List)
        .map((item) => UserAccount.fromJson((item as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<UserAccount> setRoles({
    required String userId,
    required List<String> roles,
  }) async {
    final response = await _dio.patch('/users/$userId/roles', data: {
      'roles': roles,
    });
    return UserAccount.fromJson((response.data as Map).cast<String, dynamic>());
  }
}
