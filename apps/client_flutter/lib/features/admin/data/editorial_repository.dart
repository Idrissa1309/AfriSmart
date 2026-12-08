import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'editorial_api.dart';
import 'editorial_dto.dart';

class EditorialRepository {
  final EditorialApi _api;

  EditorialRepository(this._api);

  Future<EditorialWorkspace> loadWorkspace() => _run(() async {
    final healthDiseases = await _api.listHealthDiseases();
    final plants = await _api.listPlants();
    final sources = await _api.listSources();
    final healthCategories = await _api.listHealthCategories();
    final plantCategories = await _api.listPlantCategories();
    return EditorialWorkspace(
      healthDiseases: healthDiseases,
      plants: plants,
      sources: sources,
      healthCategories: healthCategories,
      plantCategories: plantCategories,
    );
  });

  Future<HealthEditorialRecord> createDisease(Map<String, dynamic> data) =>
      _run(() => _api.createDisease(data));

  Future<HealthEditorialRecord> updateDisease({
    required String id,
    required Map<String, dynamic> data,
  }) => _run(() => _api.updateDisease(id: id, data: data));

  Future<HealthEditorialRecord> transitionDisease({
    required String id,
    required String action,
  }) => _run(() => _api.transitionDisease(id: id, action: action));

  Future<BotanyEditorialRecord> createPlant(Map<String, dynamic> data) =>
      _run(() => _api.createPlant(data));

  Future<BotanyEditorialRecord> updatePlant({
    required String id,
    required Map<String, dynamic> data,
  }) => _run(() => _api.updatePlant(id: id, data: data));

  Future<BotanyEditorialRecord> transitionPlant({
    required String id,
    required String action,
  }) => _run(() => _api.transitionPlant(id: id, action: action));

  Future<EditorialSource> createSource({
    required String title,
    required String publisher,
    required String? url,
    required String kind,
  }) => _run(
    () => _api.createSource(
      title: title,
      publisher: publisher,
      url: url,
      kind: kind,
    ),
  );

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
