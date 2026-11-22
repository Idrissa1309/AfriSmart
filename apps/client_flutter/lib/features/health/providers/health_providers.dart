import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../data/health_api.dart';
import '../data/health_dto.dart';
import '../data/health_repository.dart';

final healthRepositoryProvider = Provider<HealthRepository>((ref) {
  return HealthRepository(HealthApi(ref.watch(apiClientProvider)));
});

typedef DiseaseFilter = ({String category, String query});

/// `category` vide = toutes les catégories ; `query` vide = pas de recherche.
final healthDiseasesProvider = FutureProvider.autoDispose
    .family<List<HealthDisease>, DiseaseFilter>((ref, filter) {
  return ref.watch(healthRepositoryProvider).listDiseases(
        category: filter.category.isEmpty ? null : filter.category,
        q: filter.query.isEmpty ? null : filter.query,
      );
});

final diseaseDetailProvider = FutureProvider.autoDispose
    .family<HealthDisease, String>((ref, slug) {
  return ref.watch(healthRepositoryProvider).getDisease(slug);
});

final emergencyContactsProvider = FutureProvider.autoDispose
    .family<List<EmergencyContact>, void>((ref, _) {
  return ref.watch(healthRepositoryProvider).listEmergencyContacts();
});

final healthConsentProvider = FutureProvider.autoDispose<bool>((ref) {
  return ref.watch(healthRepositoryProvider).getHealthConsent();
});

final personalNotesProvider =
    FutureProvider.autoDispose<List<PersonalNote>>((ref) {
  return ref.watch(healthRepositoryProvider).listPersonalNotes();
});

final personalMeasurementsProvider =
    FutureProvider.autoDispose<List<PersonalMeasurement>>((ref) {
  return ref.watch(healthRepositoryProvider).listPersonalMeasurements();
});
