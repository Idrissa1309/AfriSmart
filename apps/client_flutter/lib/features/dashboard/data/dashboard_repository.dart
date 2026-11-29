import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'dashboard_api.dart';
import 'dashboard_dto.dart';

class DashboardRepository {
  final DashboardApi _api;

  DashboardRepository(this._api);

  Future<DashboardSummary> summary() async {
    try {
      return await _api.summary();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
