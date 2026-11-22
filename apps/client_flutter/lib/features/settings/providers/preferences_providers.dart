import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../data/preferences_api.dart';
import '../data/preferences_dto.dart';
import '../data/preferences_repository.dart';

final preferencesRepositoryProvider = Provider<PreferencesRepository>((ref) {
  return PreferencesRepository(PreferencesApi(ref.watch(apiClientProvider)));
});

final preferencesProvider = FutureProvider.autoDispose<Preferences>((ref) {
  return ref.watch(preferencesRepositoryProvider).get();
});
