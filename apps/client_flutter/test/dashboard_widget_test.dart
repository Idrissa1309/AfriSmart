import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:afri_smart/app/l10n/generated/app_localizations.dart';
import 'package:afri_smart/features/agriculture/data/agri_api.dart';
import 'package:afri_smart/features/agriculture/data/agri_dto.dart';
import 'package:afri_smart/features/agriculture/data/agri_repository.dart';
import 'package:afri_smart/features/agriculture/providers/agri_providers.dart';
import 'package:afri_smart/features/ai_assistant/data/ai_api.dart';
import 'package:afri_smart/features/ai_assistant/data/ai_dto.dart';
import 'package:afri_smart/features/ai_assistant/data/ai_repository.dart';
import 'package:afri_smart/features/ai_assistant/providers/ai_providers.dart';
import 'package:afri_smart/features/botany/data/botany_api.dart';
import 'package:afri_smart/features/botany/data/botany_dto.dart';
import 'package:afri_smart/features/botany/data/botany_repository.dart';
import 'package:afri_smart/features/botany/providers/botany_providers.dart';
import 'package:afri_smart/features/dashboard/presentation/dashboard_page.dart';
import 'package:afri_smart/features/health/data/health_api.dart';
import 'package:afri_smart/features/health/data/health_dto.dart';
import 'package:afri_smart/features/health/data/health_repository.dart';
import 'package:afri_smart/features/health/providers/health_providers.dart';

final _farm = Farm(
  id: 'f1',
  name: 'Exploitation Khar',
  region: 'Thiès',
  currency: 'XOF',
  createdAt: DateTime.now().subtract(const Duration(hours: 2)),
);

final _note = PersonalNote(
  id: 'n1',
  recordedAt:
      DateTime.now().subtract(const Duration(hours: 3)).toIso8601String(),
  title: 'Consultation du matin',
  body: 'Tension prise ce matin',
);

final _note2 = PersonalNote(
  id: 'n2',
  recordedAt:
      DateTime.now().subtract(const Duration(hours: 4)).toIso8601String(),
  title: 'Mesures du soir',
  body: 'Glycémie stable',
);

final _measurement = PersonalMeasurement(
  id: 'm1',
  measuredAt:
      DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
  metric: 'poids',
  value: 75.5,
  unit: 'kg',
);

final _conversation1 = ConversationDto(
  id: 'c1',
  domain: 'agriculture',
  title: 'Comment semer le mil ?',
  createdAt: '2026-11-22T10:00:00Z',
  updatedAt: '2026-11-22T10:05:00Z',
);

final _conversation2 = ConversationDto(
  id: 'c2',
  domain: 'health',
  title: 'Prévention du paludisme',
  createdAt: '2026-11-22T11:00:00Z',
  updatedAt: '2026-11-22T11:10:00Z',
);

final _plant = BotanicalPlant(
  slug: 'neem',
  scientificName: 'Azadirachta indica',
  commonName: 'Neem',
  category: 'medicinale',
  description: 'Insecticide naturel',
);

class _FakeAgriRepository extends AgricultureRepository {
  _FakeAgriRepository() : super(AgricultureApi(Dio()));

  @override
  Future<List<Farm>> listFarms() async => [_farm];

  @override
  Future<AgricultureOverview> overview() async => const AgricultureOverview(
        farms: 1,
        activeCampaigns: 1,
        totalExpenses: 0,
        totalRevenues: 0,
        grossResult: 0,
      );
}

class _FakeHealthRepository extends HealthRepository {
  _FakeHealthRepository() : super(HealthApi(Dio()));

  @override
  Future<List<PersonalNote>> listPersonalNotes() async => [_note, _note2];

  @override
  Future<List<PersonalMeasurement>> listPersonalMeasurements() async =>
      [_measurement];
}

class _FakeAiRepository extends AiRepository {
  _FakeAiRepository() : super(AiApi(Dio()));

  @override
  Future<List<ConversationDto>> listConversations() async =>
      [_conversation1, _conversation2];
}

class _FakeBotanyRepository extends BotanyRepository {
  _FakeBotanyRepository() : super(BotanyApi(Dio()));

  @override
  Future<List<BotanicalPlant>> listPlants({
    String? category,
    String? region,
    String? q,
  }) async =>
      [_plant, _plant, _plant, _plant];
}

Widget _wrap() {
  return ProviderScope(
    overrides: [
      agricultureRepositoryProvider.overrideWith((ref) => _FakeAgriRepository()),
      healthRepositoryProvider.overrideWith((ref) => _FakeHealthRepository()),
      aiRepositoryProvider.overrideWith((ref) => _FakeAiRepository()),
      botanyRepositoryProvider.overrideWith((ref) => _FakeBotanyRepository()),
    ],
    child: MaterialApp(
      locale: const Locale('fr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const DashboardPage(),
    ),
  );
}

void main() {
  testWidgets('dashboard : KPI réels, date du jour et activité récente',
      (tester) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    // KPI uniques : exploitations (overview), consultations (2 notes + 1
    // mesure), plantes (4 fiches), questions IA (2 conversations).
    expect(find.text('1'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Aujourd\'hui'), findsOneWidget);
    expect(find.text('Question IA posée'), findsNWidgets(2));
    expect(find.text('Note santé'), findsNWidgets(2));
    expect(find.text('Exploitation ajoutée'), findsOneWidget);
    expect(find.text('Comment semer le mil ?'), findsOneWidget);
    expect(find.text('Consultation du matin'), findsOneWidget);
    expect(find.text('Exploitation Khar'), findsOneWidget);
    expect(find.text('Conseil du jour'), findsOneWidget);
  });

  testWidgets('dashboard : date formatée affichée', (tester) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final today = '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/${now.year}';
    expect(find.text(today), findsOneWidget);
  });
}
