import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'health_api.dart';
import 'health_dto.dart';

class HealthRepository {
  final HealthApi _api;

  HealthRepository(this._api);

  Future<List<HealthDisease>> listDiseases({String? category, String? q}) async {
    try {
      return await _api.listDiseases(category: category, q: q);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<HealthDisease> getDisease(String slug) async {
    try {
      return await _api.getDisease(slug);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<EmergencyContact>> listEmergencyContacts() async {
    try {
      return await _api.listEmergencyContacts();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
