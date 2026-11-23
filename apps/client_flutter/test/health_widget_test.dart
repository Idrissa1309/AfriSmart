import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:afri_smart/app/l10n/generated/app_localizations.dart';
import 'package:afri_smart/features/health/data/health_api.dart';
import 'package:afri_smart/features/health/data/health_dto.dart';
import 'package:afri_smart/features/health/data/health_repository.dart';
import 'package:afri_smart/features/health/presentation/disease_detail_page.dart';
import 'package:afri_smart/features/health/presentation/health_home_page.dart';
import 'package:afri_smart/features/health/providers/health_providers.dart';

class _FakeHealthRepository extends HealthRepository {
  _FakeHealthRepository() : super(HealthApi(Dio()));

  @override
  Future<List<HealthDisease>> listDiseases({String? category, String? q}) async =>
      <HealthDisease>[];

  @override
  Future<List<EmergencyContact>> listEmergencyContacts() async => <EmergencyContact>[];
}

final _disease = HealthDisease(
  slug: 'paludisme-simple',
  title: 'Paludisme simple',
  category: 'infectieuse',
  summary:
      'Maladie parasitaire transmise par les moustiques anophèles, fréquente pendant la saison des pluies.',
  symptoms: const ['Fièvre élevée', 'Frissons'],
  warningSigns: const ['Convulsions', 'Somnolence inhabituelle'],
  prevention: const ['Moustiquaire imprégnée'],
  nutrition: 'Maintenir une bonne hydratation et une alimentation riche en fer.',
  sources: const [
    HealthSource(id: 's1', title: 'OMS — Paludisme', publisher: 'OMS', kind: 'institution'),
  ],
  publishedAt: DateTime.utc(2026, 2, 1),
  reviewedAt: DateTime.utc(2026, 1, 20),
  nextRevisionDate: DateTime.utc(2027, 1, 15),
);

class _FakeDiseaseRepository extends _FakeHealthRepository {
  @override
  Future<List<HealthDisease>> listDiseases({String? category, String? q}) async =>
      [_disease];

  @override
  Future<HealthDisease> getDisease(String slug) async => _disease;

  @override
  Future<List<EmergencyContact>> listEmergencyContacts() async => [
        const EmergencyContact(
          id: 'c1',
          name: 'SAMU National',
          phone: '15 15 15',
          category: 'ambulance',
          description: 'Urgences médicales',
          sortOrder: 1,
        ),
      ];
}

Widget _wrap({required Widget child, List<Override> overrides = const []}) {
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
      home: child,
    ),
  );
}

void main() {
  testWidgets("l'écran Santé affiche l'état vide et les filtres de catégories",
      (tester) async {
    await tester.pumpWidget(_wrap(
      overrides: [
        healthRepositoryProvider.overrideWithValue(_FakeHealthRepository()),
      ],
      child: const HealthHomePage(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Aucune fiche disponible pour le moment.'), findsOneWidget);
    expect(find.text('Tous'), findsOneWidget);
    expect(find.text('Respiratoire'), findsOneWidget);
    expect(find.text('Cardiovasculaire'), findsOneWidget);
    expect(find.text('Aucun contact d\'urgence configuré.'), findsOneWidget);
  });

  testWidgets("l'écran Santé affiche les fiches publiées et les contacts d'urgence",
      (tester) async {
    await tester.pumpWidget(_wrap(
      overrides: [
        healthRepositoryProvider.overrideWithValue(_FakeDiseaseRepository()),
      ],
      child: const HealthHomePage(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Paludisme simple'), findsNWidgets(2)); // vedette + liste
    expect(find.text('Infectieuse'), findsOneWidget);
    expect(find.text('Contacts d\'urgence'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('SAMU National'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('SAMU National'), findsOneWidget);
    expect(find.textContaining('15 15 15'), findsOneWidget);
  });

  testWidgets('la fiche maladie affiche signes d\'alerte, sources et dates',
      (tester) async {
    await tester.pumpWidget(_wrap(
      overrides: [
        healthRepositoryProvider.overrideWithValue(_FakeDiseaseRepository()),
      ],
      child: const DiseaseDetailPage(slug: 'paludisme-simple'),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Signes d\'alerte — consultez un professionnel de santé'),
        findsOneWidget);
    expect(find.text('Convulsions'), findsOneWidget);
    expect(find.text('Somnolence inhabituelle'), findsOneWidget);
    expect(find.text('Symptômes'), findsOneWidget);
    expect(find.text('Prévention'), findsOneWidget);
    expect(find.text('Nutrition'), findsOneWidget);
    expect(find.textContaining('Révisé le 20/01/2026'), findsOneWidget);
    expect(find.textContaining('Prochaine révision : 15/01/2027'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Sources'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Sources'), findsOneWidget);
    expect(find.text('OMS — Paludisme'), findsOneWidget);
  });
}
