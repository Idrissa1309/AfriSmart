import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:afri_smart/app/l10n/generated/app_localizations.dart';
import 'package:afri_smart/core/storage/token_store.dart';
import 'package:afri_smart/features/auth/data/auth_api.dart';
import 'package:afri_smart/features/auth/data/auth_repository.dart';
import 'package:afri_smart/features/auth/data/session_dto.dart';
import 'package:afri_smart/features/auth/providers/auth_repository_provider.dart';
import 'package:afri_smart/features/settings/presentation/session_management_section.dart';

class _FakeAuthRepository extends AuthRepository {
  final List<UserSession> sessions;
  final String? currentSessionId;
  final List<String> revokedSessionIds = [];

  _FakeAuthRepository({required this.sessions, required this.currentSessionId})
    : super(AuthApi(Dio()), TokenStore());

  @override
  Future<List<UserSession>> listSessions() async => sessions;

  @override
  Future<String?> readCurrentSessionId() async => currentSessionId;

  @override
  Future<void> revokeSession(String sessionId) async {
    revokedSessionIds.add(sessionId);
    sessions.removeWhere((session) => session.id == sessionId);
  }
}

Widget _wrap(_FakeAuthRepository repository) {
  return ProviderScope(
    overrides: [authRepositoryProvider.overrideWithValue(repository)],
    child: MaterialApp(
      locale: const Locale('fr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const Scaffold(
        body: SingleChildScrollView(child: SessionManagementSection()),
      ),
    ),
  );
}

UserSession _session({
  required String id,
  required String? device,
  DateTime? revokedAt,
  DateTime? expiresAt,
}) {
  final now = DateTime.now();
  return UserSession(
    id: id,
    deviceInfo: device,
    rememberMe: false,
    expiresAt: expiresAt ?? now.add(const Duration(days: 3)),
    revokedAt: revokedAt,
    createdAt: now.subtract(const Duration(hours: 1)),
  );
}

void main() {
  testWidgets('affiche la session courante et permet de révoquer une autre', (
    tester,
  ) async {
    final repository = _FakeAuthRepository(
      currentSessionId: 'current-session',
      sessions: [
        _session(id: 'current-session', device: 'Chrome'),
        _session(id: 'other-session', device: 'Firefox sur Linux'),
        _session(
          id: 'expired-session',
          device: 'Ancien appareil',
          expiresAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ],
    );

    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    expect(find.text('Cet appareil'), findsOneWidget);
    expect(find.text('Firefox sur Linux'), findsOneWidget);
    expect(find.text('Ancien appareil'), findsNothing);
    expect(find.text('Révoquer'), findsOneWidget);

    await tester.tap(find.text('Révoquer'));
    await tester.pumpAndSettle();
    expect(find.text('Révoquer cette session ?'), findsOneWidget);

    await tester.tap(find.text('Révoquer').last);
    await tester.pumpAndSettle();

    expect(repository.revokedSessionIds, ['other-session']);
    expect(find.text('Firefox sur Linux'), findsNothing);
  });

  testWidgets('désactive les révocations si la session courante est inconnue', (
    tester,
  ) async {
    final repository = _FakeAuthRepository(
      currentSessionId: null,
      sessions: [_session(id: 'other-session', device: 'Firefox sur Linux')],
    );

    await tester.pumpWidget(_wrap(repository));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Impossible d’identifier la session de cet appareil. Reconnectez-vous pour gérer vos autres sessions.',
      ),
      findsOneWidget,
    );
    expect(find.text('Révoquer'), findsNothing);
  });
}
