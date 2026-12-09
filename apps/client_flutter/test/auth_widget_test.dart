import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:afri_smart/app/l10n/generated/app_localizations.dart';
import 'package:afri_smart/app/router/app_router.dart';
import 'package:afri_smart/app/router/routes.dart';
import 'package:afri_smart/core/config/app_config.dart';
import 'package:afri_smart/core/network/api_exception.dart';
import 'package:afri_smart/core/storage/token_store.dart';
import 'package:afri_smart/features/agriculture/data/agri_api.dart';
import 'package:afri_smart/features/agriculture/data/agri_dto.dart';
import 'package:afri_smart/features/agriculture/data/agri_repository.dart';
import 'package:afri_smart/features/agriculture/providers/agri_providers.dart';
import 'package:afri_smart/features/auth/data/auth_api.dart';
import 'package:afri_smart/features/auth/data/auth_repository.dart';
import 'package:afri_smart/features/auth/data/dto.dart';
import 'package:afri_smart/features/auth/providers/auth_repository_provider.dart';
import 'package:afri_smart/features/auth/presentation/login_page.dart';
import 'package:afri_smart/features/auth/presentation/register_page.dart';
import 'package:afri_smart/features/dashboard/data/dashboard_dto.dart';
import 'package:afri_smart/features/dashboard/presentation/dashboard_page.dart';
import 'package:afri_smart/features/dashboard/providers/dashboard_providers.dart';

const _emptyDashboard = DashboardSummary(
  farms: 0,
  farmsThisMonth: 0,
  consultations: 0,
  consultationsThisMonth: 0,
  plants: 0,
  aiConversations: 0,
  aiConversationsThisMonth: 0,
  activities: [],
);

class _MemTokenStore extends TokenStore {
  @override
  Future<String?> readAccessToken() async => null;

  @override
  Future<String?> readRefreshToken() async => null;

  @override
  Future<void> save({
    required String accessToken,
    required String refreshToken,
    String? sessionId,
  }) async {}

  @override
  Future<void> clear() async {}
}

final _user = UserAccount(
  id: 'u1',
  fullName: 'Moussa Diop',
  email: 'moussa@example.sn',
  locale: 'fr',
  status: 'active',
  roles: const ['user'],
  createdAt: DateTime.utc(2026, 1, 1),
);

class _FakeAuthRepository extends AuthRepository {
  UserAccount? restored;
  Object? restoreError;
  int restoreCalls = 0;
  final loginCalls = <({String identifier, String password})>[];
  final registerCalls = <({String fullName, String identifier})>[];
  Object? loginError;
  Object? registerError;

  _FakeAuthRepository() : super(AuthApi(Dio()), _MemTokenStore());

  @override
  Future<UserAccount?> restoreSession() async {
    restoreCalls++;
    final error = restoreError;
    if (error != null) throw error;
    return restored;
  }

  @override
  Future<UserAccount> login({
    required String identifier,
    required String password,
    required bool rememberMe,
  }) async {
    loginCalls.add((identifier: identifier, password: password));
    final error = loginError;
    if (error != null) throw error;
    return _user;
  }

  @override
  Future<UserAccount> register({
    required String fullName,
    required String identifier,
    required String password,
    required bool acceptTerms,
  }) async {
    registerCalls.add((fullName: fullName, identifier: identifier));
    final error = registerError;
    if (error != null) throw error;
    return _user;
  }

  @override
  Future<void> logout() async {}
}

class _FakeAgriRepository extends AgricultureRepository {
  _FakeAgriRepository() : super(AgricultureApi(Dio()));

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

Widget _materialApp({Widget? home, GoRouter? router}) {
  final delegates = const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];
  if (router != null) {
    return MaterialApp.router(
      locale: const Locale('fr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: delegates,
      routerConfig: router,
    );
  }
  return MaterialApp(
    locale: const Locale('fr'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: delegates,
    home: home,
  );
}

void main() {
  testWidgets('connexion : une panne de restauration permet de réessayer', (
    tester,
  ) async {
    final repo = _FakeAuthRepository()
      ..restoreError = ApiException(
        'NETWORK',
        'Connexion au serveur impossible',
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: _materialApp(home: const LoginPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Connexion réseau impossible. Vérifiez votre connexion.'),
      findsOneWidget,
    );
    expect(find.text('Réessayer'), findsOneWidget);
    expect(repo.restoreCalls, 1);

    repo.restoreError = null;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(repo.restoreCalls, 2);
    expect(
      find.text('Connexion réseau impossible. Vérifiez votre connexion.'),
      findsNothing,
    );
  });

  testWidgets('inscription : une panne de restauration permet de réessayer', (
    tester,
  ) async {
    final repo = _FakeAuthRepository()
      ..restoreError = ApiException(
        'NETWORK',
        'Connexion au serveur impossible',
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: _materialApp(home: const RegisterPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Connexion réseau impossible. Vérifiez votre connexion.'),
      findsOneWidget,
    );
    expect(find.text('Réessayer'), findsOneWidget);

    repo.restoreError = null;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(repo.restoreCalls, 2);
    expect(
      find.text('Connexion réseau impossible. Vérifiez votre connexion.'),
      findsNothing,
    );
  });

  testWidgets(
    'connexion : validation bloque la soumission puis appelle le service',
    (tester) async {
      final repo = _FakeAuthRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(repo)],
          child: _materialApp(home: const LoginPage()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();

      expect(find.text('Renseignez votre email ou téléphone'), findsOneWidget);
      expect(find.text('Renseignez votre mot de passe'), findsOneWidget);
      expect(repo.loginCalls, isEmpty);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'moussa@example.sn',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'Passw0rd!2026');
      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();

      expect(repo.loginCalls, hasLength(1));
      expect(repo.loginCalls.single.identifier, 'moussa@example.sn');
      expect(repo.loginCalls.single.password, 'Passw0rd!2026');
    },
  );

  testWidgets('connexion : les identifiants refusés affichent un message', (
    tester,
  ) async {
    final repo = _FakeAuthRepository()
      ..loginError = ApiException('AUTH', 'Identifiants invalides');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: _materialApp(home: const LoginPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'moussa@example.sn',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'Mauvais!123');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Identifiants invalides'), findsOneWidget);
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('connexion : erreur réseau détaillée et réessayable', (
    tester,
  ) async {
    final repo = _FakeAuthRepository()
      ..loginError = ApiException('NETWORK', 'Connexion au serveur impossible');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: _materialApp(home: const LoginPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'moussa@example.sn',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'Mauvais!123');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(
      find.text('Connexion réseau impossible. Vérifiez votre connexion.'),
      findsOneWidget,
    );
    expect(find.text('Réessayer'), findsOneWidget);

    repo.loginError = null;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(repo.loginCalls, hasLength(2));
  });

  testWidgets('configuration API invalide donne un message exploitable', (
    tester,
  ) async {
    final repo = _FakeAuthRepository()
      ..restoreError = const AppConfigurationException();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authRepositoryProvider.overrideWithValue(repo)],
        child: _materialApp(home: const LoginPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Configuration de connexion invalide. Contactez l’assistance.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'inscription : conditions obligatoires avant création du compte',
    (tester) async {
      final repo = _FakeAuthRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(repo)],
          child: _materialApp(home: const RegisterPage()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'Moussa Diop');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'moussa@example.sn',
      );
      await tester.enterText(find.byType(TextFormField).at(2), 'Passw0rd!2026');
      await tester.enterText(find.byType(TextFormField).at(3), 'Passw0rd!2026');

      await tester.ensureVisible(find.text("S'inscrire"));
      await tester.pumpAndSettle();
      await tester.tap(find.text("S'inscrire"));
      await tester.pumpAndSettle();

      expect(
        find.text("Veuillez accepter les conditions d'utilisation."),
        findsOneWidget,
      );
      expect(repo.registerCalls, isEmpty);

      await tester.ensureVisible(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text("S'inscrire"));
      await tester.pumpAndSettle();
      await tester.tap(find.text("S'inscrire"));
      await tester.pumpAndSettle();

      expect(repo.registerCalls, hasLength(1));
      expect(repo.registerCalls.single.fullName, 'Moussa Diop');
      expect(repo.registerCalls.single.identifier, 'moussa@example.sn');
    },
  );

  testWidgets(
    'inscription : si la connexion échoue après création, on peut la réessayer',
    (tester) async {
      final repo = _FakeAuthRepository()
        ..registerError = AccountCreatedLoginFailure(
          ApiException('NETWORK', 'Connexion au serveur impossible'),
        );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(repo)],
          child: _materialApp(home: const RegisterPage()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'Moussa Diop');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'moussa@example.sn',
      );
      await tester.enterText(find.byType(TextFormField).at(2), 'Passw0rd!2026');
      await tester.enterText(find.byType(TextFormField).at(3), 'Passw0rd!2026');
      await tester.ensureVisible(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text("S'inscrire"));
      await tester.pumpAndSettle();
      await tester.tap(find.text("S'inscrire"));
      await tester.pumpAndSettle();

      expect(repo.registerCalls, hasLength(1));
      expect(
        find.text(
          'Votre compte a été créé, mais la connexion n\'a pas abouti. Réessayez sans créer un autre compte.',
        ),
        findsOneWidget,
      );

      await tester.ensureVisible(find.text('Réessayer la connexion'));
      await tester.tap(find.text('Réessayer la connexion'));
      await tester.pumpAndSettle();

      expect(repo.registerCalls, hasLength(1));
      expect(repo.loginCalls, hasLength(1));
      expect(repo.loginCalls.single.identifier, 'moussa@example.sn');
      expect(repo.loginCalls.single.password, 'Passw0rd!2026');
    },
  );

  testWidgets(
    'guard : un visiteur non connecté est renvoyé vers la connexion',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          agricultureRepositoryProvider.overrideWithValue(
            _FakeAgriRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);
      final router = container.read(routerProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _materialApp(router: router),
        ),
      );
      await tester.pumpAndSettle();

      router.go(Routes.dashboard);
      await tester.pumpAndSettle();

      expect(find.text('Bienvenue !'), findsOneWidget);
      expect(router.routeInformationProvider.value.uri.path, Routes.login);
    },
  );

  testWidgets('guard : une session restaurée accède au tableau de bord', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          _FakeAuthRepository()..restored = _user,
        ),
        agricultureRepositoryProvider.overrideWithValue(_FakeAgriRepository()),
        dashboardSummaryProvider.overrideWith((ref) async => _emptyDashboard),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: _materialApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    router.go(Routes.login);
    await tester.pumpAndSettle();

    expect(find.byType(DashboardPage), findsOneWidget);
    expect(router.routeInformationProvider.value.uri.path, Routes.dashboard);
  });

  testWidgets(
    'shell responsive : bottom nav sur mobile, sidebar sur écran large',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            _FakeAuthRepository()..restored = _user,
          ),
          agricultureRepositoryProvider.overrideWithValue(
            _FakeAgriRepository(),
          ),
          dashboardSummaryProvider.overrideWith((ref) async => _emptyDashboard),
        ],
      );
      addTearDown(container.dispose);
      final router = container.read(routerProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _materialApp(router: router),
        ),
      );
      await tester.pumpAndSettle();
      router.go(Routes.dashboard);
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Agriculture'), findsWidgets);

      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsNothing);
      expect(
        find.text('Ensemble, cultivons un avenir plus serein.'),
        findsOneWidget,
      );
    },
  );
}
