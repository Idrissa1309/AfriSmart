import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../data/botany_api.dart';
import '../data/botany_dto.dart';
import '../data/botany_repository.dart';

final botanyRepositoryProvider = Provider<BotanyRepository>((ref) {
  return BotanyRepository(BotanyApi(ref.watch(apiClientProvider)));
});

typedef PlantFilter = ({String category, String region, String query});

/// `category`/`region` vides = aucun filtre ; `query` vide = pas de recherche.
final botanicalPlantsProvider = FutureProvider.autoDispose
    .family<List<BotanicalPlant>, PlantFilter>((ref, filter) {
  return ref.watch(botanyRepositoryProvider).listPlants(
        category: filter.category.isEmpty ? null : filter.category,
        region: filter.region.isEmpty ? null : filter.region,
        q: filter.query.isEmpty ? null : filter.query,
      );
});

final plantDetailProvider = FutureProvider.autoDispose
    .family<BotanicalPlant, String>((ref, slug) {
  return ref.watch(botanyRepositoryProvider).getPlant(slug);
});

final plantRegionsProvider = FutureProvider.autoDispose
    .family<List<String>, void>((ref, _) {
  return ref.watch(botanyRepositoryProvider).listRegions();
});
