import 'package:dio/dio.dart';

import 'preferences_dto.dart';

class PreferencesApi {
  final Dio _dio;

  PreferencesApi(this._dio);

  Future<Preferences> get() async {
    final response = await _dio.get('/users/me/preferences');
    return Preferences.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<Preferences> update(Map<String, dynamic> data) async {
    final response = await _dio.patch('/users/me/preferences', data: data);
    return Preferences.fromJson((response.data as Map).cast<String, dynamic>());
  }
}
