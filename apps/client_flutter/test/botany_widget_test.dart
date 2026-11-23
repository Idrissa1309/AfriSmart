import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:afri_smart/app/l10n/generated/app_localizations.dart';
import 'package:afri_smart/features/botany/data/botany_api.dart';
import 'package:afri_smart/features/botany/data/botany_dto.dart';
import 'package:afri_smart/features/botany/data/botany_repository.dart';
import 'package:afri_smart/features/botany/presentation/botanical_home_page.dart';
import 'package:afri_smart/features/botany/presentation/plant_detail_page.dart';
import 'package:afri_smart/features/botany/providers/botany_providers.dart';

class _FakeBotanyRepository extends BotanyRepository {
  _FakeBotanyRepository() : super(BotanyApi(Dio()));

  @override
  Future<List<BotanicalPlant>> listPlants({
    String? category,
    String? region,
    String? q,
  }) async =>
      <BotanicalPlant>[];

  @override
  Future<BotanicalPlant> getPlant(String slug) async => _moringa;

  @override
  Future<List<String>> listRegions() async => ['Thiès'];
}

final _moringa = BotanicalPlant(
  slug: 'moringa-oleifera',
  scientificName: 'Moringa oleifera',
  commonName: 'Moringa',
  family: 'Moringaceae',
  nameWolof: 'Nébéday',
  namePulaar: 'Gawlo',
  category: 'alimentaire',
  region: 'Thiès',
  description:
      'Arbre dont les feuilles et les gousses sont consommées pour leur richesse en nutriments.',
  habitat: 'Zones tropicales sèches, sols bien drainés',
  benefits: const [
    PlantBenefit(label: 'Feuilles riches en fer et vitamine A', level: 'alimentaire'),
    PlantBenefit(label: 'Usage traditionnel contre la fatigue', level: 'traditionnelle'),
  ],
  traditionalUsages: const ['Les feuilles séchées sont utilisées en tisane.'],
  precautions: const ['Ne pas consommer les racines.'],
  safetyEstablished: false,
  preparations: const [
    PlantPreparation(
      name: 'Soupe de feuilles de moringa',
      kind: 'plat',
      ingredients: ['Feuilles fraîches', 'Oignon'],
      steps: ['Laver les feuilles', 'Cuire 10 minutes'],
    ),
  ],
  sources: const [
    BotanicalSource(id: 's1', title: 'FTG — Moringa', publisher: 'FTG', kind: 'institution'),
  ],
  publishedAt: DateTime.utc(2026, 3, 1),
  reviewedAt: DateTime.utc(2026, 2, 20),
  nextRevisionDate: DateTime.utc(2027, 3, 1),
);

final _baobab = BotanicalPlant(
  slug: 'adansonia-digitata',
  scientificName: 'Adansonia digitata',
  commonName: 'Baobab',
  category: 'alimentaire',
  region: 'Fatick',
  description: 'Fruit du baobab consommé en jus et feuilles utilisées en cuisine.',
);

class _SeededBotanyRepository extends _FakeBotanyRepository {
  @override
  Future<List<BotanicalPlant>> listPlants({
    String? category,
    String? region,
    String? q,
  }) async {
    final plants = <BotanicalPlant>[_moringa, _baobab];
    return plants.where((plant) {
      if (category != null && plant.category != category) return false;
      if (region != null && plant.region != region) return false;
      if (q != null &&
          !plant.scientificName.toLowerCase().contains(q.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();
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

void main() {
  testWidgets("l'écran Botanique affiche l'état vide, catégories et régions",
      (tester) async {
    await tester.pumpWidget(_wrap(
      overrides: [
        botanyRepositoryProvider.overrideWithValue(_FakeBotanyRepository()),
      ],
      child: const BotanyHomePage(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Aucune plante disponible pour le moment.'), findsOneWidget);

    await tester.tap(find.text('Toutes'));
    await tester.pumpAndSettle();
    expect(find.text('Alimentaire'), findsOneWidget);
    expect(find.text('Médicinale'), findsOneWidget);
    await tester.tap(find.text('Alimentaire').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Toutes régions'));
    await tester.pumpAndSettle();
    expect(find.text('Thiès'), findsOneWidget);
    await tester.tap(find.text('Thiès').last);
    await tester.pumpAndSettle();
  });

  testWidgets("l'écran Botanique liste les plantes et filtre par recherche",
      (tester) async {
    await tester.pumpWidget(_wrap(
      overrides: [
        botanyRepositoryProvider.overrideWithValue(_SeededBotanyRepository()),
      ],
      child: const BotanyHomePage(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Moringa'), findsOneWidget);
    expect(find.text('Baobab'), findsOneWidget);
    expect(find.textContaining('Nébéday'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'moringa');
    await tester.pumpAndSettle();

    expect(find.text('Moringa'), findsOneWidget);
    expect(find.text('Baobab'), findsNothing);
  });

  testWidgets('la fiche plante montre sécurité, preuves, précautions avant préparations',
      (tester) async {
    await tester.pumpWidget(_wrap(
      overrides: [
        botanyRepositoryProvider.overrideWithValue(_FakeBotanyRepository()),
      ],
      child: const PlantDetailPage(slug: 'moringa-oleifera'),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Moringa oleifera'), findsNWidgets(2)); // appbar + entête
    expect(find.text('Sécurité non établie'), findsOneWidget);
    expect(find.textContaining('AfriSmart ne valide aucune consommation'), findsOneWidget);
    expect(find.textContaining('Wolof : Nébéday'), findsOneWidget);
    expect(find.textContaining('Pulaar : Gawlo'), findsOneWidget);
    expect(find.text('Bénéfices'), findsOneWidget);
    expect(find.text('Alimentaire'), findsNWidgets(2)); // badge catégorie + badge niveau
    expect(find.text('Traditionnelle'), findsOneWidget);
    expect(find.text('Feuilles riches en fer et vitamine A'), findsOneWidget);
    expect(find.text('Usage traditionnel contre la fatigue'), findsOneWidget);
    expect(find.textContaining('Révisé le 20/02/2026'), findsOneWidget);
    expect(find.textContaining('Prochaine révision : 01/03/2027'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Usages traditionnels'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Usages traditionnels'), findsOneWidget);
    expect(find.textContaining('ne préjugent pas'), findsOneWidget);
    expect(find.text('Les feuilles séchées sont utilisées en tisane.'), findsOneWidget);
    expect(find.text('Ne pas consommer les racines.'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Préparations alimentaires'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Préparations alimentaires'), findsOneWidget);
    expect(find.textContaining('jamais un traitement'), findsOneWidget);
    expect(find.text('Soupe de feuilles de moringa'), findsOneWidget);
    expect(find.text('Feuilles fraîches'), findsOneWidget);
    expect(find.text('Cuire 10 minutes'), findsOneWidget);

    // Recette : les précautions restent visibles avant toute préparation
    final precautionsTop = tester.getTopLeft(find.text('Précautions')).dy;
    final preparationsTop = tester.getTopLeft(find.text('Préparations alimentaires')).dy;
    expect(precautionsTop, lessThan(preparationsTop));

    await tester.scrollUntilVisible(
      find.text('Sources'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('FTG — Moringa'), findsOneWidget);
  });
}
