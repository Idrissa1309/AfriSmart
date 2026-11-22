import 'package:freezed_annotation/freezed_annotation.dart';

part 'agri_dto.freezed.dart';
part 'agri_dto.g.dart';

@freezed
class Farm with _$Farm {
  const factory Farm({
    required String id,
    required String name,
    String? description,
    String? region,
    String? department,
    String? locality,
    @JsonKey(name: 'total_area_ha') double? totalAreaHa,
    required String currency,
    required DateTime createdAt,
  }) = _Farm;

  factory Farm.fromJson(Map<String, dynamic> json) => _$FarmFromJson(json);
}

@freezed
class Parcel with _$Parcel {
  const factory Parcel({
    required String id,
    @JsonKey(name: 'farm_id') required String farmId,
    required String name,
    @JsonKey(name: 'area_ha') double? areaHa,
    @JsonKey(name: 'soil_type') String? soilType,
    String? location,
    String? notes,
  }) = _Parcel;

  factory Parcel.fromJson(Map<String, dynamic> json) => _$ParcelFromJson(json);
}

@freezed
class Campaign with _$Campaign {
  const factory Campaign({
    required String id,
    @JsonKey(name: 'farm_id') required String farmId,
    required String name,
    String? season,
    @JsonKey(name: 'start_date') DateTime? startDate,
    @JsonKey(name: 'end_date') DateTime? endDate,
    required String status,
    String? notes,
  }) = _Campaign;

  factory Campaign.fromJson(Map<String, dynamic> json) => _$CampaignFromJson(json);
}

@freezed
class Planting with _$Planting {
  const factory Planting({
    required String id,
    @JsonKey(name: 'campaign_id') required String campaignId,
    @JsonKey(name: 'parcel_id') String? parcelId,
    @JsonKey(name: 'crop_name') required String cropName,
    String? variety,
    @JsonKey(name: 'area_ha') double? areaHa,
    @JsonKey(name: 'sowing_date') DateTime? sowingDate,
    @JsonKey(name: 'expected_harvest_date') DateTime? expectedHarvestDate,
    required String status,
    String? notes,
  }) = _Planting;

  factory Planting.fromJson(Map<String, dynamic> json) => _$PlantingFromJson(json);
}

@freezed
class Activity with _$Activity {
  const factory Activity({
    required String id,
    @JsonKey(name: 'planting_id') required String plantingId,
    required String type,
    required DateTime date,
    String? description,
  }) = _Activity;

  factory Activity.fromJson(Map<String, dynamic> json) => _$ActivityFromJson(json);
}

@freezed
class Harvest with _$Harvest {
  const factory Harvest({
    required String id,
    @JsonKey(name: 'planting_id') required String plantingId,
    required DateTime date,
    required double quantity,
    required String unit,
    required String destination,
    @JsonKey(name: 'destination_detail') String? destinationDetail,
  }) = _Harvest;

  factory Harvest.fromJson(Map<String, dynamic> json) => _$HarvestFromJson(json);
}

@freezed
class Expense with _$Expense {
  const factory Expense({
    required String id,
    @JsonKey(name: 'farm_id') required String farmId,
    @JsonKey(name: 'campaign_id') String? campaignId,
    required String category,
    required double amount,
    required DateTime date,
    String? description,
  }) = _Expense;

  factory Expense.fromJson(Map<String, dynamic> json) => _$ExpenseFromJson(json);
}

@freezed
class Revenue with _$Revenue {
  const factory Revenue({
    required String id,
    @JsonKey(name: 'farm_id') required String farmId,
    @JsonKey(name: 'campaign_id') String? campaignId,
    String? source,
    required double amount,
    required DateTime date,
    String? description,
  }) = _Revenue;

  factory Revenue.fromJson(Map<String, dynamic> json) => _$RevenueFromJson(json);
}

@freezed
class FarmSummary with _$FarmSummary {
  const factory FarmSummary({
    @JsonKey(name: 'farm_id') required String farmId,
    @JsonKey(name: 'campaign_id') String? campaignId,
    @JsonKey(name: 'total_expenses') required double totalExpenses,
    @JsonKey(name: 'total_revenues') required double totalRevenues,
    @JsonKey(name: 'gross_result') required double grossResult,
    @JsonKey(name: 'cultivated_area_ha') double? cultivatedAreaHa,
    @JsonKey(name: 'cost_per_ha') double? costPerHa,
    @JsonKey(name: 'harvest_kg') required double harvestKg,
    @JsonKey(name: 'yield_kg_per_ha') double? yieldKgPerHa,
  }) = _FarmSummary;

  factory FarmSummary.fromJson(Map<String, dynamic> json) => _$FarmSummaryFromJson(json);
}

@freezed
class PlantingDetail with _$PlantingDetail {
  const factory PlantingDetail({
    required String id,
    @JsonKey(name: 'campaign_id') required String campaignId,
    @JsonKey(name: 'parcel_id') String? parcelId,
    @JsonKey(name: 'crop_name') required String cropName,
    String? variety,
    @JsonKey(name: 'area_ha') double? areaHa,
    @JsonKey(name: 'sowing_date') DateTime? sowingDate,
    @JsonKey(name: 'expected_harvest_date') DateTime? expectedHarvestDate,
    required String status,
    String? notes,
    @Default([]) List<Activity> activities,
    @Default([]) List<Harvest> harvests,
  }) = _PlantingDetail;

  factory PlantingDetail.fromJson(Map<String, dynamic> json) => _$PlantingDetailFromJson(json);
}

@freezed
class CampaignDetail with _$CampaignDetail {
  const factory CampaignDetail({
    required String id,
    @JsonKey(name: 'farm_id') required String farmId,
    required String name,
    String? season,
    @JsonKey(name: 'start_date') DateTime? startDate,
    @JsonKey(name: 'end_date') DateTime? endDate,
    required String status,
    String? notes,
    @Default([]) List<PlantingDetail> plantings,
  }) = _CampaignDetail;

  factory CampaignDetail.fromJson(Map<String, dynamic> json) => _$CampaignDetailFromJson(json);
}

@freezed
class FarmDetail with _$FarmDetail {
  const factory FarmDetail({
    required Farm farm,
    required FarmSummary summary,
    @Default([]) List<Parcel> parcels,
    @Default([]) List<CampaignDetail> campaigns,
    @Default([]) List<Expense> expenses,
    @Default([]) List<Revenue> revenues,
  }) = _FarmDetail;

  factory FarmDetail.fromJson(Map<String, dynamic> json) => _$FarmDetailFromJson(json);
}

@freezed
class AgricultureOverview with _$AgricultureOverview {
  const factory AgricultureOverview({
    required int farms,
    @JsonKey(name: 'active_campaigns') required int activeCampaigns,
    @JsonKey(name: 'total_expenses') required double totalExpenses,
    @JsonKey(name: 'total_revenues') required double totalRevenues,
    @JsonKey(name: 'gross_result') required double grossResult,
  }) = _AgricultureOverview;

  factory AgricultureOverview.fromJson(Map<String, dynamic> json) =>
      _$AgricultureOverviewFromJson(json);
}

@freezed
class IrrigationEstimate with _$IrrigationEstimate {
  const factory IrrigationEstimate({
    @JsonKey(name: 'etc_mm_per_day') required double etcMmPerDay,
    @JsonKey(name: 'net_need_mm') required double netNeedMm,
    @JsonKey(name: 'gross_need_mm') double? grossNeedMm,
    @JsonKey(name: 'volume_m3') double? volumeM3,
    @JsonKey(name: 'area_ha') double? areaHa,
    @JsonKey(name: 'missing_data') @Default(<String>[]) List<String> missingData,
    @Default(<String>[]) List<String> hypotheses,
    required Map<String, String> units,
    required String warning,
  }) = _IrrigationEstimate;

  factory IrrigationEstimate.fromJson(Map<String, dynamic> json) =>
      _$IrrigationEstimateFromJson(json);
}
