import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:afri_smart/app/l10n/generated/app_localizations.dart';
import 'package:afri_smart/features/agriculture/data/agri_api.dart';
import 'package:afri_smart/features/agriculture/data/agri_dto.dart';
import 'package:afri_smart/features/agriculture/data/agri_repository.dart';
import 'package:afri_smart/features/agriculture/presentation/agriculture_home_page.dart';
import 'package:afri_smart/features/agriculture/providers/agri_providers.dart';

class _FakeRepository extends AgricultureRepository {
  _FakeRepository() : super(AgricultureApi(Dio()));

  @override
  Future<List<Farm>> listFarms() async => <Farm>[];

  @override
  Future<AgricultureOverview> overview() async => const AgricultureOverview(
        farms: 0,
        activeCampaigns: 0,
        totalExpenses: 0,
        totalRevenues: 0,
        grossResult: 0,
      );
}

Future<void> _pumpHome(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        agricultureRepositoryProvider.overrideWithValue(_FakeRepository()),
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
        home: const AgricultureHomePage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets("l'écran Agriculture affiche l'état vide et le bouton de création",
      (tester) async {
    await _pumpHome(tester);

    expect(find.text('Aucune exploitation pour le moment.'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('Nouvelle exploitation'), findsWidgets);
  });
}
