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
  }

  Future<void> deleteFarm(String farmId) async {
    await ref.read(agricultureRepositoryProvider).deleteFarm(farmId);
    ref.invalidateSelf();
    ref.invalidate(agricultureOverviewProvider);
  }
}

final farmsProvider =
    AsyncNotifierProvider<FarmsController, List<Farm>>(FarmsController.new);

class FarmDetailController extends FamilyAsyncNotifier<FarmDetail, String> {
  void _refresh() {
    ref.invalidateSelf();
    ref.invalidate(agricultureOverviewProvider);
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
