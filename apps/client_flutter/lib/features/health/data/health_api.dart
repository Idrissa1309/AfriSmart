import 'package:dio/dio.dart';

import 'health_dto.dart';

class HealthApi {
  final Dio _dio;

  HealthApi(this._dio);

  Future<List<HealthDisease>> listDiseases({String? category, String? q}) async {
    final response = await _dio.get('/health/diseases', queryParameters: {
      'category': ?category,
      'q': ?q,
    });
    return (response.data as List)
        .map((item) => HealthDisease.fromJson((item as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<HealthDisease> getDisease(String slug) async {
    final response = await _dio.get('/health/diseases/$slug');
    return HealthDisease.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<List<EmergencyContact>> listEmergencyContacts() async {
    final response = await _dio.get('/health/emergency-contacts');
    return (response.data as List)
        .map(
            (item) => EmergencyContact.fromJson((item as Map).cast<String, dynamic>()))
        .toList();
  }
}
