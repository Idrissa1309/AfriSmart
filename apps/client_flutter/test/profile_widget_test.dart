import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:afri_smart/app/l10n/generated/app_localizations.dart';
import 'package:afri_smart/features/auth/data/dto.dart';
import 'package:afri_smart/features/auth/providers/auth_controller.dart';
import 'package:afri_smart/features/settings/data/preferences_dto.dart';
import 'package:afri_smart/features/settings/presentation/profile_page.dart';
import 'package:afri_smart/features/settings/providers/preferences_providers.dart';
import 'package:afri_smart/features/settings/providers/session_management_provider.dart';

final _user = UserAccount(
  id: 'u1',
  fullName: 'Moussa Diop',
  email: 'moussa@example.sn',
  phone: '+221771234567',
  locale: 'wo',
  status: 'active',
  roles: const ['admin'],
  createdAt: DateTime.utc(2026, 1, 1),
);

({String fullName, String? email, String? phone, String? locale})? _lastUpdate;
String? _lastVerificationCode;

class _FakeAuthController extends AuthController {
  @override
  FutureOr<UserAccount?> build() => _user;

  @override
  Future<void> updateProfile({
    String? fullName,
    String? email,
    String? phone,
    String? locale,
  }) async {
    _lastUpdate = (
      fullName: fullName!,
      email: email,
      phone: phone,
      locale: locale,
    );
    state = AsyncData(_user);
  }

  @override
  Future<String?> requestEmailVerification() async => '123456';

  @override
  Future<void> confirmEmailVerification(String code) async {
    _lastVerificationCode = code;
    state = AsyncData(_user.copyWith(emailVerified: true));
  }
}

Widget _wrap() {
  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(_FakeAuthController.new),
      preferencesProvider.overrideWith(
        (ref) async => const Preferences(
          language: 'wo',
          currency: 'XOF',
          unitsProfile: 'metric',
          dateFormat: 'dd/MM/yyyy',
        ),
      ),
      sessionManagementProvider.overrideWith(
        (ref) async => const SessionManagementData(
          sessions: [],
          currentSessionId: 'current-session',
        ),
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
      home: const ProfilePage(),
    ),
  );
}

void main() {
  setUp(() {
    _lastUpdate = null;
    _lastVerificationCode = null;
  });

  testWidgets('profil : carte administration visible pour un admin', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    // Le nom apparaît dans la carte profil et pré-remplit le champ de formulaire.
    expect(find.text('Moussa Diop'), findsNWidgets(2));

    // La carte administration se trouve dans l'onglet Sécurité (maquette 9).
    await tester.tap(find.text('Sécurité'));
    await tester.pumpAndSettle();
    expect(find.text('Administration'), findsOneWidget);
  });

  testWidgets(
    'profil : ne propose pas de photo sans fonction de téléversement',
    (tester) async {
      await tester.pumpWidget(_wrap());
      await tester.pumpAndSettle();

      expect(find.text('Modifier la photo'), findsNothing);
      expect(find.text('Bientôt disponible'), findsNothing);
    },
  );

  testWidgets('profil : édition du nom enregistrée via updateProfile', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Awa Diop');
    await tester.enterText(find.byType(TextField).at(1), 'awa@example.sn');
    await tester.ensureVisible(find.text('Modifier mon profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modifier mon profil'));
    await tester.pumpAndSettle();

    expect(_lastUpdate?.fullName, 'Awa Diop');
    expect(_lastUpdate?.email, 'awa@example.sn');
    expect(_lastUpdate?.locale, isNull);
    expect(find.text('Profil mis à jour'), findsOneWidget);
  });

  testWidgets('profil : ne propose que la langue actuellement disponible', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    expect(find.text('Français'), findsOneWidget);
    expect(find.text('Wolof'), findsNothing);
    expect(find.text('English'), findsNothing);

    await tester.tap(find.text('Préférences'));
    await tester.pumpAndSettle();
    expect(find.text('Français'), findsOneWidget);
    expect(find.text('Wolof'), findsNothing);
    expect(find.text('English'), findsNothing);
  });

  testWidgets('profil : vérifie l’adresse email avec le code reçu', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Vérifier mon email'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(
      find.text(
        'Code de vérification (environnement de développement) : 123456',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Confirmer').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(_lastVerificationCode, '123456');
    expect(find.text('Adresse email vérifiée'), findsOneWidget);
    expect(find.text('Adresse email vérifiée.'), findsOneWidget);
  });
}
