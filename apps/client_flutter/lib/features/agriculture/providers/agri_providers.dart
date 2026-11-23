import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../data/agri_api.dart';
import '../data/agri_dto.dart';
import '../data/agri_repository.dart';

final agricultureRepositoryProvider = Provider<AgricultureRepository>((ref) {
  return AgricultureRepository(AgricultureApi(ref.watch(apiClientProvider)));
});

final agricultureOverviewProvider = FutureProvider<AgricultureOverview>((ref) {
  return ref.watch(agricultureRepositoryProvider).overview();
});

class FarmsController extends AsyncNotifier<List<Farm>> {
  @override
  FutureOr<List<Farm>> build() {
    return ref.watch(agricultureRepositoryProvider).listFarms();
  }

  Future<void> createFarm({
    required String name,
    String? region,
    String? locality,
    double? totalAreaHa,
  }) async {
    await ref.read(agricultureRepositoryProvider).createFarm(
          name: name,
          region: region,
          locality: locality,
          totalAreaHa: totalAreaHa,
        );
    ref.invalidateSelf();
    ref.invalidate(agricultureOverviewProvider);
    ref.invalidate(agriAggregatesProvider);
  }

  Future<void> deleteFarm(String farmId) async {
    await ref.read(agricultureRepositoryProvider).deleteFarm(farmId);
    ref.invalidateSelf();
    ref.invalidate(agricultureOverviewProvider);
    ref.invalidate(agriAggregatesProvider);
  }
}

final farmsProvider =
    AsyncNotifierProvider<FarmsController, List<Farm>>(FarmsController.new);

class FarmDetailController extends FamilyAsyncNotifier<FarmDetail, String> {
  void _refresh() {
    ref.invalidateSelf();
    ref.invalidate(agricultureOverviewProvider);
    ref.invalidate(agriAggregatesProvider);
  }

  @override
  FutureOr<FarmDetail> build(String arg) {
    return ref.watch(agricultureRepositoryProvider).getFarmDetail(arg);
  }

  Future<void> addParcel({
    required String name,
    double? areaHa,
    String? soilType,
  }) async {
    await ref.read(agricultureRepositoryProvider).createParcel(
          farmId: arg,
          name: name,
          areaHa: areaHa,
          soilType: soilType,
        );
    _refresh();
  }

  Future<void> addCampaign({
    required String name,
    String? season,
    DateTime? startDate,
  }) async {
    await ref.read(agricultureRepositoryProvider).createCampaign(
          farmId: arg,
          name: name,
          season: season,
          startDate: startDate,
        );
    _refresh();
  }

  Future<void> closeCampaign(String campaignId) async {
    await ref.read(agricultureRepositoryProvider).closeCampaign(campaignId);
    _refresh();
  }

  Future<void> addPlanting({
    required String campaignId,
    required String cropName,
    String? parcelId,
    String? variety,
    double? areaHa,
    DateTime? sowingDate,
  }) async {
    await ref.read(agricultureRepositoryProvider).createPlanting(
          campaignId: campaignId,
          cropName: cropName,
          parcelId: parcelId,
          variety: variety,
          areaHa: areaHa,
          sowingDate: sowingDate,
        );
    _refresh();
  }

  Future<void> addActivity({
    required String plantingId,
    required String type,
    required DateTime date,
    String? description,
  }) async {
    await ref.read(agricultureRepositoryProvider).createActivity(
          plantingId: plantingId,
          type: type,
          date: date,
          description: description,
        );
    _refresh();
  }

  Future<void> addHarvest({
    required String plantingId,
    required DateTime date,
    required double quantity,
    required String unit,
    required String destination,
  }) async {
    await ref.read(agricultureRepositoryProvider).createHarvest(
          plantingId: plantingId,
          date: date,
          quantity: quantity,
          unit: unit,
          destination: destination,
        );
    _refresh();
  }

  Future<void> addExpense({
    required String category,
    required double amount,
    required DateTime date,
    String? campaignId,
    String? description,
  }) async {
    await ref.read(agricultureRepositoryProvider).createExpense(
          farmId: arg,
          category: category,
          amount: amount,
          date: date,
          campaignId: campaignId,
          description: description,
        );
    _refresh();
  }

  Future<void> addRevenue({
    required double amount,
    required DateTime date,
    String? campaignId,
    String? source,
    String? description,
  }) async {
    await ref.read(agricultureRepositoryProvider).createRevenue(
          farmId: arg,
          amount: amount,
          date: date,
          campaignId: campaignId,
          source: source,
          description: description,
        );
    _refresh();
  }
}

final farmDetailProvider = AsyncNotifierProvider.family<FarmDetailController, FarmDetail, String>(
  FarmDetailController.new,
);

class AgriAggregates {
  const AgriAggregates({
    required this.farms,
    required this.campaignsByFarm,
    required this.plantingsByCampaign,
    required this.activities,
    required this.harvests,
    required this.expenses,
    required this.revenues,
    required this.summaries,
  });

  final List<Farm> farms;
  final Map<String, List<Campaign>> campaignsByFarm;
  final Map<String, List<Planting>> plantingsByCampaign;
  final List<Activity> activities;
  final List<Harvest> harvests;
  final List<Expense> expenses;
  final List<Revenue> revenues;
  final Map<String, FarmSummary> summaries;
}

final agriAggregatesProvider = FutureProvider<AgriAggregates>((ref) async {
  final repo = ref.watch(agricultureRepositoryProvider);
  final farms = await repo.listFarms();
  final campaignsByFarm = <String, List<Campaign>>{};
  final plantingsByCampaign = <String, List<Planting>>{};
  final activities = <Activity>[];
  final harvests = <Harvest>[];
  final expenses = <Expense>[];
  final revenues = <Revenue>[];
  final summaries = <String, FarmSummary>{};
  for (final farm in farms) {
    final campaigns = await repo.listCampaigns(farm.id);
    campaignsByFarm[farm.id] = campaigns;
    for (final campaign in campaigns) {
      final plantings = await repo.listPlantings(campaign.id);
      plantingsByCampaign[campaign.id] = plantings;
      for (final planting in plantings) {
        activities.addAll(await repo.listActivities(planting.id));
        harvests.addAll(await repo.listHarvests(planting.id));
      }
    }
    expenses.addAll(await repo.listExpenses(farm.id));
    revenues.addAll(await repo.listRevenues(farm.id));
    summaries[farm.id] = await repo.farmSummary(farm.id);
  }
  return AgriAggregates(
    farms: farms,
    campaignsByFarm: campaignsByFarm,
    plantingsByCampaign: plantingsByCampaign,
    activities: activities,
    harvests: harvests,
    expenses: expenses,
    revenues: revenues,
    summaries: summaries,
  );
});
