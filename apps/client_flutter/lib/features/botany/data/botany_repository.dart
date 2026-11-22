import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'botany_api.dart';
import 'botany_dto.dart';

class BotanyRepository {
  final BotanyApi _api;

  BotanyRepository(this._api);

  Future<List<BotanicalPlant>> listPlants({
    String? category,
    String? region,
    String? q,
  }) async {
    try {
      return await _api.listPlants(category: category, region: region, q: q);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<BotanicalPlant> getPlant(String slug) async {
    try {
      return await _api.getPlant(slug);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<String>> listRegions() async {
    try {
      return await _api.listRegions();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
