import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/session_dto.dart';
import '../../auth/providers/auth_repository_provider.dart';

class SessionManagementData {
  final List<UserSession> sessions;
  final String? currentSessionId;

  const SessionManagementData({
    required this.sessions,
    required this.currentSessionId,
  });
}

final sessionManagementProvider =
    FutureProvider.autoDispose<SessionManagementData>((ref) async {
      final repository = ref.watch(authRepositoryProvider);
      final sessions = await repository.listSessions();
      final currentSessionId = await repository.readCurrentSessionId();
      return SessionManagementData(
        sessions: sessions,
        currentSessionId: currentSessionId,
      );
    });
