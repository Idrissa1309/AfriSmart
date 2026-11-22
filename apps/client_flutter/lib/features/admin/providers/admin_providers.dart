import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../auth/data/dto.dart';
import '../data/admin_api.dart';
import '../data/admin_repository.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(AdminApi(ref.watch(apiClientProvider)));
});

final adminUsersQueryProvider = StateProvider<String>((ref) => '');

final adminUsersProvider = FutureProvider.autoDispose<List<UserAccount>>((ref) {
  final q = ref.watch(adminUsersQueryProvider);
  return ref.watch(adminRepositoryProvider).listUsers(q: q);
});
