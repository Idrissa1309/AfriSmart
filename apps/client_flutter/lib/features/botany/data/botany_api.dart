import 'package:dio/dio.dart';

import 'botany_dto.dart';

class BotanyApi {
  final Dio _dio;

  BotanyApi(this._dio);

  Future<List<BotanicalPlant>> listPlants({
    String? category,
    String? region,
    String? q,
  }) async {
    final response = await _dio.get('/botany/plants', queryParameters: {
      'category': ?category,
      'region': ?region,
      'q': ?q,
    });
    return (response.data as List)
        .map((item) => BotanicalPlant.fromJson((item as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<BotanicalPlant> getPlant(String slug) async {
    final response = await _dio.get('/botany/plants/$slug');
    return BotanicalPlant.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<List<String>> listRegions() async {
    final response = await _dio.get('/botany/regions');
    final regions = (response.data as Map)['regions'];
    return List<String>.from(regions as List);
  }
}
