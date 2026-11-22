// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agri_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$FarmImpl _$$FarmImplFromJson(Map<String, dynamic> json) => _$FarmImpl(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  region: json['region'] as String?,
  department: json['department'] as String?,
  locality: json['locality'] as String?,
  totalAreaHa: (json['total_area_ha'] as num?)?.toDouble(),
  currency: json['currency'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$$FarmImplToJson(_$FarmImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'region': instance.region,
      'department': instance.department,
      'locality': instance.locality,
      'total_area_ha': instance.totalAreaHa,
      'currency': instance.currency,
      'createdAt': instance.createdAt.toIso8601String(),
    };

_$ParcelImpl _$$ParcelImplFromJson(Map<String, dynamic> json) => _$ParcelImpl(
  id: json['id'] as String,
  farmId: json['farm_id'] as String,
  name: json['name'] as String,
  areaHa: (json['area_ha'] as num?)?.toDouble(),
  soilType: json['soil_type'] as String?,
  location: json['location'] as String?,
  notes: json['notes'] as String?,
);

Map<String, dynamic> _$$ParcelImplToJson(_$ParcelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'farm_id': instance.farmId,
      'name': instance.name,
      'area_ha': instance.areaHa,
      'soil_type': instance.soilType,
      'location': instance.location,
      'notes': instance.notes,
    };

_$CampaignImpl _$$CampaignImplFromJson(Map<String, dynamic> json) =>
    _$CampaignImpl(
      id: json['id'] as String,
      farmId: json['farm_id'] as String,
      name: json['name'] as String,
      season: json['season'] as String?,
      startDate: json['start_date'] == null
          ? null
          : DateTime.parse(json['start_date'] as String),
      endDate: json['end_date'] == null
          ? null
          : DateTime.parse(json['end_date'] as String),
      status: json['status'] as String,
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$$CampaignImplToJson(_$CampaignImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'farm_id': instance.farmId,
      'name': instance.name,
      'season': instance.season,
      'start_date': instance.startDate?.toIso8601String(),
      'end_date': instance.endDate?.toIso8601String(),
      'status': instance.status,
      'notes': instance.notes,
    };

_$PlantingImpl _$$PlantingImplFromJson(Map<String, dynamic> json) =>
    _$PlantingImpl(
      id: json['id'] as String,
      campaignId: json['campaign_id'] as String,
      parcelId: json['parcel_id'] as String?,
      cropName: json['crop_name'] as String,
      variety: json['variety'] as String?,
      areaHa: (json['area_ha'] as num?)?.toDouble(),
      sowingDate: json['sowing_date'] == null
          ? null
          : DateTime.parse(json['sowing_date'] as String),
      expectedHarvestDate: json['expected_harvest_date'] == null
          ? null
          : DateTime.parse(json['expected_harvest_date'] as String),
      status: json['status'] as String,
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$$PlantingImplToJson(_$PlantingImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'campaign_id': instance.campaignId,
      'parcel_id': instance.parcelId,
      'crop_name': instance.cropName,
      'variety': instance.variety,
      'area_ha': instance.areaHa,
      'sowing_date': instance.sowingDate?.toIso8601String(),
      'expected_harvest_date': instance.expectedHarvestDate?.toIso8601String(),
      'status': instance.status,
      'notes': instance.notes,
    };

_$ActivityImpl _$$ActivityImplFromJson(Map<String, dynamic> json) =>
    _$ActivityImpl(
      id: json['id'] as String,
      plantingId: json['planting_id'] as String,
      type: json['type'] as String,
      date: DateTime.parse(json['date'] as String),
      description: json['description'] as String?,
    );

Map<String, dynamic> _$$ActivityImplToJson(_$ActivityImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'planting_id': instance.plantingId,
      'type': instance.type,
      'date': instance.date.toIso8601String(),
      'description': instance.description,
    };

_$HarvestImpl _$$HarvestImplFromJson(Map<String, dynamic> json) =>
    _$HarvestImpl(
      id: json['id'] as String,
      plantingId: json['planting_id'] as String,
      date: DateTime.parse(json['date'] as String),
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String,
      destination: json['destination'] as String,
      destinationDetail: json['destination_detail'] as String?,
    );

Map<String, dynamic> _$$HarvestImplToJson(_$HarvestImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'planting_id': instance.plantingId,
      'date': instance.date.toIso8601String(),
      'quantity': instance.quantity,
      'unit': instance.unit,
      'destination': instance.destination,
      'destination_detail': instance.destinationDetail,
    };

_$ExpenseImpl _$$ExpenseImplFromJson(Map<String, dynamic> json) =>
    _$ExpenseImpl(
      id: json['id'] as String,
      farmId: json['farm_id'] as String,
      campaignId: json['campaign_id'] as String?,
      category: json['category'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      description: json['description'] as String?,
    );

Map<String, dynamic> _$$ExpenseImplToJson(_$ExpenseImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'farm_id': instance.farmId,
      'campaign_id': instance.campaignId,
      'category': instance.category,
      'amount': instance.amount,
      'date': instance.date.toIso8601String(),
      'description': instance.description,
    };

_$RevenueImpl _$$RevenueImplFromJson(Map<String, dynamic> json) =>
    _$RevenueImpl(
      id: json['id'] as String,
      farmId: json['farm_id'] as String,
      campaignId: json['campaign_id'] as String?,
      source: json['source'] as String?,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      description: json['description'] as String?,
    );

Map<String, dynamic> _$$RevenueImplToJson(_$RevenueImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'farm_id': instance.farmId,
      'campaign_id': instance.campaignId,
      'source': instance.source,
      'amount': instance.amount,
      'date': instance.date.toIso8601String(),
      'description': instance.description,
    };

_$FarmSummaryImpl _$$FarmSummaryImplFromJson(Map<String, dynamic> json) =>
    _$FarmSummaryImpl(
      farmId: json['farm_id'] as String,
      campaignId: json['campaign_id'] as String?,
      totalExpenses: (json['total_expenses'] as num).toDouble(),
      totalRevenues: (json['total_revenues'] as num).toDouble(),
      grossResult: (json['gross_result'] as num).toDouble(),
      cultivatedAreaHa: (json['cultivated_area_ha'] as num?)?.toDouble(),
      costPerHa: (json['cost_per_ha'] as num?)?.toDouble(),
      harvestKg: (json['harvest_kg'] as num).toDouble(),
      yieldKgPerHa: (json['yield_kg_per_ha'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$$FarmSummaryImplToJson(_$FarmSummaryImpl instance) =>
    <String, dynamic>{
      'farm_id': instance.farmId,
      'campaign_id': instance.campaignId,
      'total_expenses': instance.totalExpenses,
      'total_revenues': instance.totalRevenues,
      'gross_result': instance.grossResult,
      'cultivated_area_ha': instance.cultivatedAreaHa,
      'cost_per_ha': instance.costPerHa,
      'harvest_kg': instance.harvestKg,
      'yield_kg_per_ha': instance.yieldKgPerHa,
    };

_$PlantingDetailImpl _$$PlantingDetailImplFromJson(Map<String, dynamic> json) =>
    _$PlantingDetailImpl(
      id: json['id'] as String,
      campaignId: json['campaign_id'] as String,
      parcelId: json['parcel_id'] as String?,
      cropName: json['crop_name'] as String,
      variety: json['variety'] as String?,
      areaHa: (json['area_ha'] as num?)?.toDouble(),
      sowingDate: json['sowing_date'] == null
          ? null
          : DateTime.parse(json['sowing_date'] as String),
      expectedHarvestDate: json['expected_harvest_date'] == null
          ? null
          : DateTime.parse(json['expected_harvest_date'] as String),
      status: json['status'] as String,
      notes: json['notes'] as String?,
      activities:
          (json['activities'] as List<dynamic>?)
              ?.map((e) => Activity.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      harvests:
          (json['harvests'] as List<dynamic>?)
              ?.map((e) => Harvest.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$PlantingDetailImplToJson(
  _$PlantingDetailImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'campaign_id': instance.campaignId,
  'parcel_id': instance.parcelId,
  'crop_name': instance.cropName,
  'variety': instance.variety,
  'area_ha': instance.areaHa,
  'sowing_date': instance.sowingDate?.toIso8601String(),
  'expected_harvest_date': instance.expectedHarvestDate?.toIso8601String(),
  'status': instance.status,
  'notes': instance.notes,
  'activities': instance.activities,
  'harvests': instance.harvests,
};

_$CampaignDetailImpl _$$CampaignDetailImplFromJson(Map<String, dynamic> json) =>
    _$CampaignDetailImpl(
      id: json['id'] as String,
      farmId: json['farm_id'] as String,
      name: json['name'] as String,
      season: json['season'] as String?,
      startDate: json['start_date'] == null
          ? null
          : DateTime.parse(json['start_date'] as String),
      endDate: json['end_date'] == null
          ? null
          : DateTime.parse(json['end_date'] as String),
      status: json['status'] as String,
      notes: json['notes'] as String?,
      plantings:
          (json['plantings'] as List<dynamic>?)
              ?.map((e) => PlantingDetail.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$CampaignDetailImplToJson(
  _$CampaignDetailImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'farm_id': instance.farmId,
  'name': instance.name,
  'season': instance.season,
  'start_date': instance.startDate?.toIso8601String(),
  'end_date': instance.endDate?.toIso8601String(),
  'status': instance.status,
  'notes': instance.notes,
  'plantings': instance.plantings,
};

_$FarmDetailImpl _$$FarmDetailImplFromJson(Map<String, dynamic> json) =>
    _$FarmDetailImpl(
      farm: Farm.fromJson(json['farm'] as Map<String, dynamic>),
      summary: FarmSummary.fromJson(json['summary'] as Map<String, dynamic>),
      parcels:
          (json['parcels'] as List<dynamic>?)
              ?.map((e) => Parcel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      campaigns:
          (json['campaigns'] as List<dynamic>?)
              ?.map((e) => CampaignDetail.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      expenses:
          (json['expenses'] as List<dynamic>?)
              ?.map((e) => Expense.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      revenues:
          (json['revenues'] as List<dynamic>?)
              ?.map((e) => Revenue.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$FarmDetailImplToJson(_$FarmDetailImpl instance) =>
    <String, dynamic>{
      'farm': instance.farm,
      'summary': instance.summary,
      'parcels': instance.parcels,
      'campaigns': instance.campaigns,
      'expenses': instance.expenses,
      'revenues': instance.revenues,
    };

_$AgricultureOverviewImpl _$$AgricultureOverviewImplFromJson(
  Map<String, dynamic> json,
) => _$AgricultureOverviewImpl(
  farms: (json['farms'] as num).toInt(),
  activeCampaigns: (json['active_campaigns'] as num).toInt(),
  totalExpenses: (json['total_expenses'] as num).toDouble(),
  totalRevenues: (json['total_revenues'] as num).toDouble(),
  grossResult: (json['gross_result'] as num).toDouble(),
);

Map<String, dynamic> _$$AgricultureOverviewImplToJson(
  _$AgricultureOverviewImpl instance,
) => <String, dynamic>{
  'farms': instance.farms,
  'active_campaigns': instance.activeCampaigns,
  'total_expenses': instance.totalExpenses,
  'total_revenues': instance.totalRevenues,
  'gross_result': instance.grossResult,
};

_$IrrigationEstimateImpl _$$IrrigationEstimateImplFromJson(
  Map<String, dynamic> json,
) => _$IrrigationEstimateImpl(
  etcMmPerDay: (json['etc_mm_per_day'] as num).toDouble(),
  netNeedMm: (json['net_need_mm'] as num).toDouble(),
  grossNeedMm: (json['gross_need_mm'] as num?)?.toDouble(),
  volumeM3: (json['volume_m3'] as num?)?.toDouble(),
  areaHa: (json['area_ha'] as num?)?.toDouble(),
  missingData:
      (json['missing_data'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  hypotheses:
      (json['hypotheses'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  units: Map<String, String>.from(json['units'] as Map),
  warning: json['warning'] as String,
);

Map<String, dynamic> _$$IrrigationEstimateImplToJson(
  _$IrrigationEstimateImpl instance,
) => <String, dynamic>{
  'etc_mm_per_day': instance.etcMmPerDay,
  'net_need_mm': instance.netNeedMm,
  'gross_need_mm': instance.grossNeedMm,
  'volume_m3': instance.volumeM3,
  'area_ha': instance.areaHa,
  'missing_data': instance.missingData,
  'hypotheses': instance.hypotheses,
  'units': instance.units,
  'warning': instance.warning,
};
