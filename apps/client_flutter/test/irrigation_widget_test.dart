import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:afri_smart/app/l10n/generated/app_localizations.dart';
import 'package:afri_smart/features/agriculture/data/agri_api.dart';
import 'package:afri_smart/features/agriculture/data/agri_dto.dart';
import 'package:afri_smart/features/agriculture/data/agri_repository.dart';
import 'package:afri_smart/features/agriculture/presentation/irrigation_page.dart';
import 'package:afri_smart/features/agriculture/providers/agri_providers.dart';

class _FakeAgriRepository extends AgricultureRepository {
  _FakeAgriRepository() : super(AgricultureApi(Dio()));

  @override
  Future<IrrigationEstimate> estimateIrrigation({
    required double kc,
    required double et0Mm,
    double effectiveRainMm = 0.0,
    double? areaHa,
    double? efficiency,
  }) async {
    final etc = (kc * et0Mm * 100).round() / 100;
    final net = (etc - effectiveRainMm) <= 0 ? 0.0 : etc - effectiveRainMm;
    if (efficiency == null) {
      return IrrigationEstimate(
        etcMmPerDay: etc,
        netNeedMm: net,
        missingData: [
          'surface (ha) — volume non calculé',
          'efficacité du système — besoin brut non calculé',
        ],
        hypotheses: const [
          'ETc = Kc × ET0',
          'Besoin net = ETc − pluie efficace (borné à 0)',
        ],
        units: const {
          'etc': 'mm/jour',
          'net': 'mm/jour',
          'gross': 'mm/jour',
          'volume': 'm³',
        },
        warning: 'Estimation indicative : dépend des hypothèses saisies.',
      );
    }
    final gross = (net / efficiency * 100).round() / 100;
    return IrrigationEstimate(
      etcMmPerDay: etc,
      netNeedMm: net,
      grossNeedMm: gross,
      volumeM3: areaHa == null ? null : (gross * 10 * areaHa * 10).round() / 10,
      areaHa: areaHa,
      missingData: const [],
      hypotheses: const [
        'ETc = Kc × ET0',
        'Volume = besoin brut (mm) × 10 × surface (ha)',
      ],
      units: const {
        'etc': 'mm/jour',
        'net': 'mm/jour',
        'gross': 'mm/jour',
        'volume': 'm³',
      },
      warning: 'Estimation indicative : dépend des hypothèses saisies.',
    );
  }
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

/// Remplit les champs par index : 0 = Kc, 1 = ET0, 2 = pluie, 3 = surface.
Future<void> _fill(WidgetTester tester, Map<int, String> values) async {
  final fields = find.byType(TextField);
  for (final entry in values.entries) {
    await tester.enterText(fields.at(entry.key), entry.value);
  }
}

Future<void> _estimate(WidgetTester tester) async {
  await tester.tap(find.text('Estimer'));
  await tester.pump();
  await tester.pumpAndSettle();
}

Future<void> _selectSystem(WidgetTester tester, String label) async {
  await tester.tap(find.byType(DropdownButtonFormField<String?>));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('le calcul complet affiche ETc, volume, hypothèses et avertissement',
      (tester) async {
    await tester.pumpWidget(_wrap(
      overrides: [
        agricultureRepositoryProvider.overrideWithValue(_FakeAgriRepository()),
      ],
      child: const IrrigationPage(),
    ));
    await tester.pumpAndSettle();

    await _fill(tester, {0: '1.0', 1: '5.0', 3: '2.0'});
    await _selectSystem(tester, 'Gravitaire (50 %)');
    await _estimate(tester);

    expect(find.text('5.0 mm/jour'), findsNWidgets(2)); // ETc + besoin net
    expect(find.text('10.0 mm/jour'), findsOneWidget); // besoin brut
    expect(find.text('200.0 m³'), findsOneWidget); // volume
    expect(find.text('Hypothèses de calcul'), findsOneWidget);
    // sous-titre + hypothèse
    expect(find.textContaining('ETc = Kc × ET0'), findsNWidgets(2));
    expect(find.textContaining('Estimation indicative'), findsOneWidget);
    expect(find.text('Données manquantes'), findsNothing);
  });

  testWidgets('sans surface ni système, les données manquantes sont listées',
      (tester) async {
    await tester.pumpWidget(_wrap(
      overrides: [
        agricultureRepositoryProvider.overrideWithValue(_FakeAgriRepository()),
      ],
      child: const IrrigationPage(),
    ));
    await tester.pumpAndSettle();

    await _fill(tester, {0: '1.0', 1: '5.0'});
    await _estimate(tester);

    expect(find.text('5.0 mm/jour'), findsNWidgets(2));
    expect(find.textContaining('volume non calculé'), findsOneWidget);
    expect(find.textContaining('besoin brut non calculé'), findsOneWidget);
    expect(find.textContaining('Estimation indicative'), findsOneWidget);
  });

  testWidgets('la pluie efficace excédentaire borne le besoin net à zéro',
      (tester) async {
    await tester.pumpWidget(_wrap(
      overrides: [
        agricultureRepositoryProvider.overrideWithValue(_FakeAgriRepository()),
      ],
      child: const IrrigationPage(),
    ));
    await tester.pumpAndSettle();

    await _fill(tester, {0: '1.0', 1: '3.0', 2: '4.0'});
    await _estimate(tester);

    expect(find.text('3.0 mm/jour'), findsOneWidget); // ETc seul
    expect(find.text('0.0 mm/jour'), findsOneWidget); // besoin net borné
    expect(find.textContaining('Estimation indicative'), findsOneWidget);
  });
}
