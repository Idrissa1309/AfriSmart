import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:afri_smart/app/l10n/generated/app_localizations.dart';
import 'package:afri_smart/features/dashboard/data/dashboard_api.dart';
import 'package:afri_smart/features/dashboard/data/dashboard_dto.dart';
import 'package:afri_smart/features/dashboard/data/dashboard_repository.dart';
import 'package:afri_smart/features/dashboard/presentation/dashboard_page.dart';
import 'package:afri_smart/features/dashboard/providers/dashboard_providers.dart';
import 'package:afri_smart/features/notifications/data/notification_dto.dart';
import 'package:afri_smart/features/notifications/data/notifications_api.dart';
import 'package:afri_smart/features/notifications/data/notifications_repository.dart';
import 'package:afri_smart/features/notifications/providers/notifications_providers.dart';
import 'package:afri_smart/features/shell/presentation/app_shell.dart';

class _FakeDashboardRepository extends DashboardRepository {
  _FakeDashboardRepository() : super(DashboardApi(Dio()));

  @override
  Future<DashboardSummary> summary() async => DashboardSummary(
        farms: 1,
        farmsThisMonth: 1,
        consultations: 3,
        consultationsThisMonth: 2,
        plants: 4,
        aiConversations: 2,
        aiConversationsThisMonth: 1,
        activities: [
          DashboardActivity(
            kind: 'ai_question',
            createdAt: DateTime.now().subtract(const Duration(hours: 1)),
          ),
          DashboardActivity(
            kind: 'health_note',
            createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          ),
          DashboardActivity(
            kind: 'health_note',
            createdAt: DateTime.now().subtract(const Duration(hours: 3)),
          ),
          DashboardActivity(
            kind: 'farm_added',
            createdAt: DateTime.now().subtract(const Duration(hours: 4)),
          ),
          DashboardActivity(
            kind: 'ai_question',
            createdAt: DateTime.now().subtract(const Duration(hours: 5)),
          ),
        ],
      );
}

class _FakeNotificationsRepository extends NotificationsRepository {
  _FakeNotificationsRepository() : super(NotificationsApi(Dio()));

  final List<NotificationDto> _items = [
    NotificationDto(
      id: 'notice-1',
      kind: 'content_health_published',
      title: 'Nouvelle fiche santé',
      body: 'Une nouvelle fiche santé validée est disponible.',
      createdAt: DateTime.now(),
      readAt: null,
    ),
  ];

  @override
  Future<List<NotificationDto>> list() async => List.of(_items);

  @override
  Future<void> markRead(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    final item = _items[index];
    _items[index] = NotificationDto(
      id: item.id,
      kind: item.kind,
      title: item.title,
      body: item.body,
      createdAt: item.createdAt,
      readAt: DateTime.now(),
    );
  }

  @override
  Future<void> markAllRead() async {
    for (var index = 0; index < _items.length; index++) {
      final item = _items[index];
      _items[index] = NotificationDto(
        id: item.id,
        kind: item.kind,
        title: item.title,
        body: item.body,
        createdAt: item.createdAt,
        readAt: DateTime.now(),
      );
    }
  }
}

Widget _wrap(Widget home, {List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      locale: const Locale('fr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
    ),
  );
}

void main() {
  testWidgets('dashboard : agrégats serveur et activités récentes',
      (tester) async {
    await tester.pumpWidget(_wrap(
      const DashboardPage(),
      overrides: [
        dashboardRepositoryProvider.overrideWith(
          (ref) => _FakeDashboardRepository(),
        ),
      ],
    ));
    await tester.pumpAndSettle();

    expect(find.text('1'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Aujourd\'hui'), findsOneWidget);
    expect(find.text('Question IA posée'), findsNWidgets(2));
    expect(find.text('Note santé'), findsNWidgets(2));
    expect(find.text('Exploitation ajoutée'), findsOneWidget);
    expect(find.text('Conseil du jour'), findsOneWidget);
  });

  testWidgets('notifications : contenu chargé et marquage global',
      (tester) async {
    final repository = _FakeNotificationsRepository();
    await tester.pumpWidget(_wrap(
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => showNotificationsSheet(context),
              child: const Text('Ouvrir'),
            ),
          ),
        ),
      ),
      overrides: [
        notificationsRepositoryProvider.overrideWith((ref) => repository),
      ],
    ));

    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
    expect(find.text('Nouvelle fiche santé'), findsOneWidget);
    expect(find.text('Tout marquer comme lu'), findsOneWidget);

    await tester.tap(find.text('Tout marquer comme lu'));
    await tester.pumpAndSettle();
    expect(find.text('Tout marquer comme lu'), findsNothing);
    expect(find.text('Nouvelle fiche santé'), findsOneWidget);
  });
}
