import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../data/notification_dto.dart';
import '../data/notifications_api.dart';
import '../data/notifications_repository.dart';

final notificationsRepositoryProvider =
    Provider<NotificationsRepository>((ref) {
  return NotificationsRepository(NotificationsApi(ref.watch(apiClientProvider)));
});

final notificationsProvider =
    FutureProvider.autoDispose<List<NotificationDto>>(
  (ref) => ref.watch(notificationsRepositoryProvider).list(),
);
