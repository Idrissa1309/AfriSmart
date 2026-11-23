import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../../auth/data/dto.dart';
import 'admin_api.dart';

class AdminRepository {
  final AdminApi _api;

  AdminRepository(this._api);

  Future<List<UserAccount>> listUsers({
    String? q,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      return await _api.listUsers(
        q: (q?.isEmpty ?? true) ? null : q,
        limit: limit,
        offset: offset,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<UserAccount> setRoles({
    required String userId,
    required List<String> roles,
  }) async {
    try {
      return await _api.setRoles(userId: userId, roles: roles);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
