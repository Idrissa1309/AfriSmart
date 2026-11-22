import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:afri_smart/app/l10n/generated/app_localizations.dart';
import 'package:afri_smart/features/health/data/health_api.dart';
import 'package:afri_smart/features/health/data/health_dto.dart';
import 'package:afri_smart/features/health/data/health_repository.dart';
import 'package:afri_smart/features/health/presentation/personal_health_page.dart';
import 'package:afri_smart/features/health/providers/health_providers.dart';

class _FakePersonalHealthRepository extends HealthRepository {
  _FakePersonalHealthRepository() : super(HealthApi(Dio()));

  bool consent = false;

  @override
  Future<bool> getHealthConsent() async => consent;

  @override
  Future<bool> setHealthConsent(bool value) async => consent = value;

  @override
  Future<List<PersonalNote>> listPersonalNotes() async => const [
        PersonalNote(
          id: 'n1',
          recordedAt: '2026-11-20',
          title: 'Consultation',
          body: 'Tension contrôlée chez le médecin.',
        ),
      ];

  @override
  Future<List<PersonalMeasurement>> listPersonalMeasurements() async => const [
        PersonalMeasurement(
          id: 'm1',
          measuredAt: '2026-11-20',
          metric: 'poids',
          value: 75.5,
          unit: 'kg',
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
  testWidgets('sans consentement, la porte opt-in bloque puis autorise',
      (tester) async {
    final repository = _FakePersonalHealthRepository();
    await tester.pumpWidget(_wrap(
      overrides: [healthRepositoryProvider.overrideWithValue(repository)],
      child: const PersonalHealthPage(),
    ));
    await tester.pumpAndSettle();

    // Écran de consentement : aucune donnée personnelle affichée
    expect(find.textContaining('Le suivi santé est facultatif'), findsOneWidget);
    expect(find.text('Consultation'), findsNothing);

    await tester.tap(find.text('Activer le suivi santé'));
    await tester.pumpAndSettle();

    // Après consentement : notes et mesures visibles
    expect(find.text('Consultation'), findsOneWidget);
    expect(find.textContaining('Tension contrôlée'), findsOneWidget);
    expect(find.text('Poids'), findsOneWidget);
    expect(find.text('75.5 kg'), findsOneWidget);
    expect(find.textContaining('jamais utilisées par l\'IA'), findsOneWidget);
  });

  testWidgets('le consentement révoqué réaffiche la porte opt-in',
      (tester) async {
    final repository = _FakePersonalHealthRepository()..consent = true;
    await tester.pumpWidget(_wrap(
      overrides: [healthRepositoryProvider.overrideWithValue(repository)],
      child: const PersonalHealthPage(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Consultation'), findsOneWidget);

    // Le switch d'entête est actif : le désactiver révoque l'accès
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(find.textContaining('Le suivi santé est facultatif'), findsOneWidget);
    expect(find.text('Consultation'), findsNothing);
    expect(repository.consent, isFalse);
  });
}
