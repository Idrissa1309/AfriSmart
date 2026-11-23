import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../auth/data/dto.dart';
import '../data/admin_api.dart';
import '../data/admin_repository.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(AdminApi(ref.watch(apiClientProvider)));
});

final adminUsersQueryProvider = StateProvider<String>((ref) => '');
final adminUsersLimitProvider = StateProvider<int>((ref) => 10);
final adminUsersOffsetProvider = StateProvider<int>((ref) => 0);

final adminUsersPageProvider =
    FutureProvider.autoDispose<(List<UserAccount>, bool)>((ref) async {
  final q = ref.watch(adminUsersQueryProvider);
  final limit = ref.watch(adminUsersLimitProvider);
  final offset = ref.watch(adminUsersOffsetProvider);
  final users = await ref
      .watch(adminRepositoryProvider)
      .listUsers(q: q, limit: limit + 1, offset: offset);
  final hasNext = users.length > limit;
  return (hasNext ? users.sublist(0, limit) : users, hasNext);
});
