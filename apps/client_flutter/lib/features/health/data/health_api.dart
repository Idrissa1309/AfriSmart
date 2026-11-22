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

  Future<HealthPreferences> getPreferences() async {
    final response = await _dio.get('/users/me/preferences');
    return HealthPreferences.fromJson(
        (response.data as Map).cast<String, dynamic>());
  }

  Future<HealthPreferences> updatePreferences(Map<String, dynamic> data) async {
    final response = await _dio.patch('/users/me/preferences', data: data);
    return HealthPreferences.fromJson(
        (response.data as Map).cast<String, dynamic>());
  }

  Future<List<PersonalNote>> listPersonalNotes() async {
    final response = await _dio.get('/health/personal/notes');
    return (response.data as List)
        .map((item) => PersonalNote.fromJson((item as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<PersonalNote> createPersonalNote({
    required String recordedAt,
    String? title,
    required String body,
  }) async {
    final response = await _dio.post('/health/personal/notes', data: {
      'recorded_at': recordedAt,
      'title': ?title,
      'body': body,
    });
    return PersonalNote.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<void> deletePersonalNote(String id) async {
    await _dio.delete('/health/personal/notes/$id');
  }

  Future<List<PersonalMeasurement>> listPersonalMeasurements() async {
    final response = await _dio.get('/health/personal/measurements');
    return (response.data as List)
        .map((item) =>
            PersonalMeasurement.fromJson((item as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<PersonalMeasurement> createPersonalMeasurement({
    required String measuredAt,
    required String metric,
    required double value,
    required String unit,
  }) async {
    final response = await _dio.post('/health/personal/measurements', data: {
      'measured_at': measuredAt,
      'metric': metric,
      'value': value,
      'unit': unit,
    });
    return PersonalMeasurement.fromJson(
        (response.data as Map).cast<String, dynamic>());
  }

  Future<void> deletePersonalMeasurement(String id) async {
    await _dio.delete('/health/personal/measurements/$id');
  }
}
