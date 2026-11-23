import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import 'agri_api.dart';
import 'agri_dto.dart';

class AgricultureRepository {
  final AgricultureApi _api;

  AgricultureRepository(this._api);

  Future<List<Farm>> listFarms() async {
    try {
      return await _api.listFarms();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<Campaign>> listCampaigns(String farmId) async {
    try {
      return await _api.listCampaigns(farmId);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<Planting>> listPlantings(String campaignId) async {
    try {
      return await _api.listPlantings(campaignId);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<Activity>> listActivities(String plantingId) async {
    try {
      return await _api.listActivities(plantingId);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<Harvest>> listHarvests(String plantingId) async {
    try {
      return await _api.listHarvests(plantingId);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<Expense>> listExpenses(String farmId) async {
    try {
      return await _api.listExpenses(farmId);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<Revenue>> listRevenues(String farmId) async {
    try {
      return await _api.listRevenues(farmId);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<FarmSummary> farmSummary(String farmId) async {
    try {
      return await _api.farmSummary(farmId);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Farm> createFarm({
    required String name,
    String? region,
    String? locality,
    double? totalAreaHa,
  }) async {
    try {
      return await _api.createFarm(
        name: name,
        region: region,
        locality: locality,
        totalAreaHa: totalAreaHa,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> deleteFarm(String farmId) async {
    try {
      await _api.deleteFarm(farmId);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<FarmDetail> getFarmDetail(String farmId) async {
    try {
      return await _api.getFarmDetail(farmId);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Parcel> createParcel({
    required String farmId,
    required String name,
    double? areaHa,
    String? soilType,
  }) async {
    try {
      return await _api.createParcel(
        farmId: farmId,
        name: name,
        areaHa: areaHa,
        soilType: soilType,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Campaign> createCampaign({
    required String farmId,
    required String name,
    String? season,
    DateTime? startDate,
  }) async {
    try {
      return await _api.createCampaign(
        farmId: farmId,
        name: name,
        season: season,
        startDate: startDate,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> closeCampaign(String campaignId) async {
    try {
      await _api.closeCampaign(campaignId);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<Planting> createPlanting({
    required String campaignId,
    required String cropName,
    String? parcelId,
    String? variety,
    double? areaHa,
    DateTime? sowingDate,
  }) async {
    try {
      return await _api.createPlanting(
        campaignId: campaignId,
        cropName: cropName,
        parcelId: parcelId,
        variety: variety,
        areaHa: areaHa,
        sowingDate: sowingDate,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> createActivity({
    required String plantingId,
    required String type,
    required DateTime date,
    String? description,
  }) async {
    try {
      await _api.createActivity(
        plantingId: plantingId,
        type: type,
        date: date,
        description: description,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> createHarvest({
    required String plantingId,
    required DateTime date,
    required double quantity,
    required String unit,
    required String destination,
  }) async {
    try {
      await _api.createHarvest(
        plantingId: plantingId,
        date: date,
        quantity: quantity,
        unit: unit,
        destination: destination,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> createExpense({
    required String farmId,
    required String category,
    required double amount,
    required DateTime date,
    String? campaignId,
    String? description,
  }) async {
    try {
      await _api.createExpense(
        farmId: farmId,
        category: category,
        amount: amount,
        date: date,
        campaignId: campaignId,
        description: description,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> createRevenue({
    required String farmId,
    required double amount,
    required DateTime date,
    String? campaignId,
    String? source,
    String? description,
  }) async {
    try {
      await _api.createRevenue(
        farmId: farmId,
        amount: amount,
        date: date,
        campaignId: campaignId,
        source: source,
        description: description,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<AgricultureOverview> overview() async {
    try {
      return await _api.overview();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<IrrigationEstimate> estimateIrrigation({
    required double kc,
    required double et0Mm,
    double effectiveRainMm = 0.0,
    double? areaHa,
    double? efficiency,
  }) async {
    try {
      return await _api.estimateIrrigation(
        kc: kc,
        et0Mm: et0Mm,
        effectiveRainMm: effectiveRainMm,
        areaHa: areaHa,
        efficiency: efficiency,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
