import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:afri_smart/app/l10n/generated/app_localizations.dart';
import 'package:afri_smart/features/landing/presentation/landing_page.dart';

Future<void> _pumpLanding(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('fr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const LandingPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('la landing affiche le titre et les trois piliers',
      (tester) async {
    await _pumpLanding(tester);

    expect(find.text('AfriSmart'), findsWidgets);
    expect(
      find.text(
          'Une plateforme intelligente au service de l\'agriculture, de la santé et du savoir africain'),
      findsOneWidget,
    );
    expect(find.text('Agriculture'), findsWidgets);
    expect(find.text('Santé'), findsWidgets);
    expect(find.text('Botanique'), findsWidgets);
  });

  testWidgets('la landing affiche les appels à l\'action', (tester) async {
    await _pumpLanding(tester);

    expect(find.text('Commencer maintenant'), findsOneWidget);
    expect(find.text('En savoir plus'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
  });
}
