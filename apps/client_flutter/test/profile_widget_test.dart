import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:afri_smart/app/l10n/generated/app_localizations.dart';
import 'package:afri_smart/features/auth/data/dto.dart';
import 'package:afri_smart/features/auth/providers/auth_controller.dart';
import 'package:afri_smart/features/settings/presentation/profile_page.dart';

final _user = UserAccount(
  id: 'u1',
  fullName: 'Moussa Diop',
  email: 'moussa@example.sn',
  phone: '+221771234567',
  locale: 'fr',
  status: 'active',
  roles: const ['admin'],
  createdAt: DateTime.utc(2026, 1, 1),
);

({String fullName, String? email, String? phone, String? locale})? _lastUpdate;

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
}

Widget _wrap() {
  return ProviderScope(
    overrides: [authControllerProvider.overrideWith(_FakeAuthController.new)],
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
  setUp(() => _lastUpdate = null);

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
    expect(_lastUpdate?.locale, 'fr');
    expect(find.text('Profil mis à jour'), findsOneWidget);
  });
}
