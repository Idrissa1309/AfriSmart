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

  Future<bool> getHealthConsent() async {
    try {
      final preferences = await _api.getPreferences();
      return preferences.healthTrackingConsent;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<bool> setHealthConsent(bool consent) async {
    try {
      final preferences = await _api.updatePreferences({
        'health_tracking_consent': consent,
      });
      return preferences.healthTrackingConsent;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<PersonalNote>> listPersonalNotes() async {
    try {
      return await _api.listPersonalNotes();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<PersonalNote> createPersonalNote({
    required String recordedAt,
    String? title,
    required String body,
  }) async {
    try {
      return await _api.createPersonalNote(
          recordedAt: recordedAt, title: title, body: body);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> deletePersonalNote(String id) async {
    try {
      await _api.deletePersonalNote(id);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<PersonalMeasurement>> listPersonalMeasurements() async {
    try {
      return await _api.listPersonalMeasurements();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<PersonalMeasurement> createPersonalMeasurement({
    required String measuredAt,
    required String metric,
    required double value,
    required String unit,
  }) async {
    try {
      return await _api.createPersonalMeasurement(
        measuredAt: measuredAt,
        metric: metric,
        value: value,
        unit: unit,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> deletePersonalMeasurement(String id) async {
    try {
      await _api.deletePersonalMeasurement(id);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
