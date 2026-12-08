import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../data/editorial_api.dart';
import '../data/editorial_repository.dart';
import '../data/editorial_dto.dart';

final editorialRepositoryProvider = Provider<EditorialRepository>((ref) {
  return EditorialRepository(EditorialApi(ref.watch(apiClientProvider)));
});

final editorialWorkspaceProvider =
    FutureProvider.autoDispose<EditorialWorkspace>((ref) {
      return ref.watch(editorialRepositoryProvider).loadWorkspace();
    });
