import 'package:dio/dio.dart';

import 'editorial_dto.dart';

class EditorialApi {
  final Dio _dio;

  EditorialApi(this._dio);

  Future<List<HealthEditorialRecord>> listHealthDiseases() async {
    final response = await _dio.get('/health/admin/diseases');
    return _parseList(response.data, HealthEditorialRecord.fromJson);
  }

  Future<List<BotanyEditorialRecord>> listPlants() async {
    final response = await _dio.get('/botany/admin/plants');
    return _parseList(response.data, BotanyEditorialRecord.fromJson);
  }

  Future<List<EditorialSource>> listSources() async {
    final response = await _dio.get('/health/sources');
    return _parseList(response.data, EditorialSource.fromJson);
  }

  Future<List<EditorialCategory>> listHealthCategories() async {
    final response = await _dio.get('/health/categories');
    return _parseCategoryList(response.data);
  }

  Future<List<EditorialCategory>> listPlantCategories() async {
    final response = await _dio.get('/botany/categories');
    return _parseCategoryList(response.data);
  }

  Future<HealthEditorialRecord> createDisease(Map<String, dynamic> data) async {
    final response = await _dio.post('/health/admin/diseases', data: data);
    return HealthEditorialRecord.fromJson(_parseMap(response.data));
  }

  Future<HealthEditorialRecord> updateDisease({
    required String id,
    required Map<String, dynamic> data,
  }) async {
    final response = await _dio.patch(
      '/health/admin/diseases/${Uri.encodeComponent(id)}',
      data: data,
    );
    return HealthEditorialRecord.fromJson(_parseMap(response.data));
  }

  Future<HealthEditorialRecord> transitionDisease({
    required String id,
    required String action,
  }) async {
    final response = await _dio.post(
      '/health/admin/diseases/${Uri.encodeComponent(id)}/transition',
      data: {'action': action},
    );
    return HealthEditorialRecord.fromJson(_parseMap(response.data));
  }

  Future<BotanyEditorialRecord> createPlant(Map<String, dynamic> data) async {
    final response = await _dio.post('/botany/admin/plants', data: data);
    return BotanyEditorialRecord.fromJson(_parseMap(response.data));
  }

  Future<BotanyEditorialRecord> updatePlant({
    required String id,
    required Map<String, dynamic> data,
  }) async {
    final response = await _dio.patch(
      '/botany/admin/plants/${Uri.encodeComponent(id)}',
      data: data,
    );
    return BotanyEditorialRecord.fromJson(_parseMap(response.data));
  }

  Future<BotanyEditorialRecord> transitionPlant({
    required String id,
    required String action,
  }) async {
    final response = await _dio.post(
      '/botany/admin/plants/${Uri.encodeComponent(id)}/transition',
      data: {'action': action},
    );
    return BotanyEditorialRecord.fromJson(_parseMap(response.data));
  }

  Future<EditorialSource> createSource({
    required String title,
    required String publisher,
    required String? url,
    required String kind,
  }) async {
    final response = await _dio.post(
      '/health/sources',
      data: {'title': title, 'publisher': publisher, 'url': url, 'kind': kind},
    );
    return EditorialSource.fromJson(_parseMap(response.data));
  }

  List<T> _parseList<T>(
    dynamic data,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (data is! List) {
      throw const FormatException('Réponse de contenu inattendue');
    }
    return data
        .map((item) => fromJson(_parseMap(item)))
        .toList(growable: false);
  }

  List<EditorialCategory> _parseCategoryList(dynamic data) {
    final response = _parseMap(data);
    return _parseList(response['categories'], EditorialCategory.fromJson);
  }

  Map<String, dynamic> _parseMap(dynamic data) {
    if (data is! Map) {
      throw const FormatException('Objet éditorial invalide');
    }
    return Map<String, dynamic>.from(data);
  }
}
