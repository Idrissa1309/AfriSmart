import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'preferences_api.dart';
import 'preferences_dto.dart';

class PreferencesRepository {
  final PreferencesApi _api;

  PreferencesRepository(this._api);

  Future<Preferences> get() async {
    try {
      return await _api.get();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Preferences> update(Map<String, dynamic> data) async {
    try {
      return await _api.update(data);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
