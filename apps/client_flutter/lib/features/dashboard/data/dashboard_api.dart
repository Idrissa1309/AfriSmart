import 'package:dio/dio.dart';

import 'dashboard_dto.dart';

class DashboardApi {
  final Dio _dio;

  DashboardApi(this._dio);

  Future<DashboardSummary> summary() async {
    final response = await _dio.get('/dashboard/summary');
    return DashboardSummary.fromJson(
        (response.data as Map).cast<String, dynamic>());
  }
}
