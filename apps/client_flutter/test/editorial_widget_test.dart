import 'dart:async';

import 'package:afri_smart/app/l10n/generated/app_localizations.dart';
import 'package:afri_smart/features/admin/data/editorial_api.dart';
import 'package:afri_smart/features/admin/data/editorial_dto.dart';
import 'package:afri_smart/features/admin/data/editorial_repository.dart';
import 'package:afri_smart/features/admin/presentation/editorial_admin_page.dart';
import 'package:afri_smart/features/admin/providers/editorial_providers.dart';
import 'package:afri_smart/features/auth/data/dto.dart';
import 'package:afri_smart/features/auth/providers/auth_controller.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _admin = UserAccount(
  id: 'admin-1',
  fullName: 'Admin AfriSmart',
  email: 'admin@example.sn',
  locale: 'fr',
  status: 'active',
  roles: const ['admin'],
  createdAt: DateTime.utc(2026, 1, 1),
);

class _FakeAuthController extends AuthController {
  @override
  FutureOr<UserAccount?> build() => _admin;
}

class _FakeEditorialRepository extends EditorialRepository {
  _FakeEditorialRepository() : super(_FakeApi());

  @override
  Future<EditorialWorkspace> loadWorkspace() async => EditorialWorkspace(
    healthDiseases: [
      HealthEditorialRecord(
        id: 'health-1',
        status: 'brouillon',
        updatedAt: DateTime.utc(2026, 12, 8),
        nextRevisionDate: null,
        sourceIds: [],
        slug: 'paludisme',
        title: 'Paludisme',
        category: 'infectieuse',
        summary: 'Résumé sanitaire de test',
        symptoms: ['Fièvre'],
        warningSigns: [],
        prevention: [],
        nutrition: null,
        reviewedAt: null,
      ),
    ],
    plants: [],
    sources: [],
    healthCategories: [
      EditorialCategory(code: 'infectieuse', label: 'Infectieuse'),
    ],
    plantCategories: [
      EditorialCategory(code: 'medicinale', label: 'Médicinale'),
    ],
  );
}

class _FakeApi extends EditorialApi {
  _FakeApi() : super(Dio());
}

Widget _wrap() => ProviderScope(
  overrides: [
    authControllerProvider.overrideWith(_FakeAuthController.new),
    editorialRepositoryProvider.overrideWith(
      (ref) => _FakeEditorialRepository(),
    ),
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
    home: const EditorialAdminPage(),
  ),
);

void main() {
  testWidgets('éditeur éditorial : affiche les fiches Santé et les actions', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    expect(find.text('Paludisme'), findsOneWidget);
    expect(find.text('Brouillon'), findsOneWidget);
    expect(find.text('Nouvelle fiche santé'), findsOneWidget);
    expect(find.text('Soumettre'), findsOneWidget);
  });

  testWidgets('éditeur éditorial : permet de changer de domaine', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Botanique'));
    await tester.pumpAndSettle();

    expect(find.text('Aucune fiche Botanique à gérer.'), findsOneWidget);
    expect(find.text('Nouvelle fiche botanique'), findsOneWidget);
  });
}
