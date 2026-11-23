import 'package:dio/dio.dart';

import 'agri_dto.dart';

class AgricultureApi {
  final Dio _dio;

  AgricultureApi(this._dio);

  Future<List<Farm>> listFarms() async {
    final response = await _dio.get('/agriculture/farms');
    return (response.data as List).map((e) => Farm.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  Future<List<Campaign>> listCampaigns(String farmId) async {
    final response = await _dio.get('/agriculture/farms/$farmId/campaigns');
    return (response.data as List).map((e) => Campaign.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  Future<List<Planting>> listPlantings(String campaignId) async {
    final response = await _dio.get('/agriculture/campaigns/$campaignId/plantings');
    return (response.data as List).map((e) => Planting.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  Future<List<Activity>> listActivities(String plantingId) async {
    final response = await _dio.get('/agriculture/plantings/$plantingId/activities');
    return (response.data as List).map((e) => Activity.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  Future<List<Harvest>> listHarvests(String plantingId) async {
    final response = await _dio.get('/agriculture/plantings/$plantingId/harvests');
    return (response.data as List).map((e) => Harvest.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  Future<List<Expense>> listExpenses(String farmId) async {
    final response = await _dio.get('/agriculture/farms/$farmId/expenses');
    return (response.data as List).map((e) => Expense.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  Future<List<Revenue>> listRevenues(String farmId) async {
    final response = await _dio.get('/agriculture/farms/$farmId/revenues');
    return (response.data as List).map((e) => Revenue.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  Future<FarmSummary> farmSummary(String farmId) async {
    final response = await _dio.get('/agriculture/farms/$farmId/summary');
    return FarmSummary.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<Farm> createFarm({
    required String name,
    String? region,
    String? locality,
    double? totalAreaHa,
  }) async {
    final response = await _dio.post('/agriculture/farms', data: {
      'name': name,
      'region': ?region,
      'locality': ?locality,
      'total_area_ha': ?totalAreaHa,
    });
    return Farm.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<void> deleteFarm(String farmId) async {
    await _dio.delete('/agriculture/farms/$farmId');
  }

  Future<FarmDetail> getFarmDetail(String farmId) async {
    final response = await _dio.get('/agriculture/farms/$farmId/detail');
    return FarmDetail.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<Parcel> createParcel({
    required String farmId,
    required String name,
    double? areaHa,
    String? soilType,
  }) async {
    final response = await _dio.post('/agriculture/farms/$farmId/parcels', data: {
      'name': name,
      'area_ha': ?areaHa,
      'soil_type': ?soilType,
    });
    return Parcel.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<Campaign> createCampaign({
    required String farmId,
    required String name,
    String? season,
    DateTime? startDate,
  }) async {
    final response = await _dio.post('/agriculture/farms/$farmId/campaigns', data: {
      'name': name,
      'season': ?season,
      'start_date': ?startDate?.toIso8601String().substring(0, 10),
    });
    return Campaign.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<void> closeCampaign(String campaignId) async {
    await _dio.patch('/agriculture/campaigns/$campaignId', data: {'status': 'closed'});
  }

  Future<Planting> createPlanting({
    required String campaignId,
    required String cropName,
    String? parcelId,
    String? variety,
    double? areaHa,
    DateTime? sowingDate,
  }) async {
    final response = await _dio.post('/agriculture/campaigns/$campaignId/plantings', data: {
      'crop_name': cropName,
      'parcel_id': ?parcelId,
      'variety': ?variety,
      'area_ha': ?areaHa,
      'sowing_date': ?sowingDate?.toIso8601String().substring(0, 10),
    });
    return Planting.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<void> createActivity({
    required String plantingId,
    required String type,
    required DateTime date,
    String? description,
  }) async {
    await _dio.post('/agriculture/plantings/$plantingId/activities', data: {
      'type': type,
      'date': date.toIso8601String().substring(0, 10),
      'description': ?description,
    });
  }

  Future<void> createHarvest({
    required String plantingId,
    required DateTime date,
    required double quantity,
    required String unit,
    required String destination,
  }) async {
    await _dio.post('/agriculture/plantings/$plantingId/harvests', data: {
      'date': date.toIso8601String().substring(0, 10),
      'quantity': quantity,
      'unit': unit,
      'destination': destination,
    });
  }

  Future<void> createExpense({
    required String farmId,
    required String category,
    required double amount,
    required DateTime date,
    String? campaignId,
    String? description,
  }) async {
    await _dio.post('/agriculture/farms/$farmId/expenses', data: {
      'category': category,
      'amount': amount,
      'date': date.toIso8601String().substring(0, 10),
      'campaign_id': ?campaignId,
      'description': ?description,
    });
  }

  Future<void> createRevenue({
    required String farmId,
    required double amount,
    required DateTime date,
    String? campaignId,
    String? source,
    String? description,
  }) async {
    await _dio.post('/agriculture/farms/$farmId/revenues', data: {
      'amount': amount,
      'date': date.toIso8601String().substring(0, 10),
      'campaign_id': ?campaignId,
      'source': ?source,
      'description': ?description,
    });
  }

  Future<AgricultureOverview> overview() async {
    final response = await _dio.get('/agriculture/overview');
    return AgricultureOverview.fromJson((response.data as Map).cast<String, dynamic>());
  }

  Future<IrrigationEstimate> estimateIrrigation({
    required double kc,
    required double et0Mm,
    double effectiveRainMm = 0.0,
    double? areaHa,
    double? efficiency,
  }) async {
    final response = await _dio.post('/agriculture/irrigation/estimate', data: {
      'kc': kc,
      'et0_mm': et0Mm,
      'effective_rain_mm': effectiveRainMm,
      'area_ha': ?areaHa,
      'efficiency': ?efficiency,
    });
    return IrrigationEstimate.fromJson(
        (response.data as Map).cast<String, dynamic>());
  }
}
