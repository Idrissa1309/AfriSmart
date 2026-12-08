import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/providers/auth_controller.dart';
import '../../features/admin/presentation/admin_page.dart';
import '../../features/admin/presentation/editorial_admin_page.dart';
import '../../features/agriculture/presentation/agriculture_home_page.dart';
import '../../features/agriculture/presentation/farm_detail_page.dart';
import '../../features/agriculture/presentation/irrigation_page.dart';
import '../../features/ai_assistant/presentation/chat_page.dart';
import '../../features/auth/presentation/forgot_password_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/register_page.dart';
import '../../features/botany/presentation/botanical_home_page.dart';
import '../../features/botany/presentation/plant_detail_page.dart';
import '../../features/dashboard/presentation/dashboard_page.dart';
import '../../features/health/presentation/disease_detail_page.dart';
import '../../features/health/presentation/health_home_page.dart';
import '../../features/health/presentation/personal_health_page.dart';
import '../../features/landing/presentation/landing_page.dart';
import '../../features/settings/presentation/profile_page.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../features/shell/presentation/app_shell.dart';
import 'routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    // Sans initialLocation : le web démarre sur l'URL du navigateur
    // (deep-links et rafraîchissements respectés) ; le natif démarre sur '/'.
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      if (auth.isLoading) return null;
      final isLoggedIn = auth.value != null;
      final location = state.matchedLocation;
      final isAuthScreen =
          location == Routes.login ||
          location == Routes.register ||
          location == Routes.forgotPassword;
      final isPublic = location == Routes.landing || isAuthScreen;
      if (!isLoggedIn && !isPublic) return Routes.login;
      if (isLoggedIn && isAuthScreen) return Routes.dashboard;
      final roles = auth.value?.roles ?? const <String>[];
      if (location == Routes.administration && !roles.contains('admin')) {
        return Routes.dashboard;
      }
      if (location == Routes.editorialAdministration &&
          !roles.any(
            (role) => const ['contributor', 'expert', 'admin'].contains(role),
          )) {
        return Routes.dashboard;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.landing,
        builder: (context, state) => const LandingPage(),
      ),
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: Routes.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: Routes.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.dashboard,
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.agriculture,
                builder: (context, state) => const AgricultureHomePage(),
                routes: [
                  GoRoute(
                    path: 'farm/:farmId',
                    builder: (context, state) =>
                        FarmDetailPage(farmId: state.pathParameters['farmId']!),
                  ),
                  GoRoute(
                    path: 'irrigation',
                    builder: (context, state) => const IrrigationPage(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.sante,
                builder: (context, state) => const HealthHomePage(),
                routes: [
                  GoRoute(
                    path: 'maladie/:slug',
                    builder: (context, state) =>
                        DiseaseDetailPage(slug: state.pathParameters['slug']!),
                  ),
                  GoRoute(
                    path: 'personnel',
                    builder: (context, state) => const PersonalHealthPage(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.botanique,
                builder: (context, state) => const BotanyHomePage(),
                routes: [
                  GoRoute(
                    path: 'plante/:slug',
                    builder: (context, state) =>
                        PlantDetailPage(slug: state.pathParameters['slug']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.assistant,
                builder: (context, state) => const AiChatPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.profile,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: Routes.settings,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: Routes.administration,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AdminPage(),
      ),
      GoRoute(
        path: Routes.editorialAdministration,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const EditorialAdminPage(),
      ),
    ],
  );

  ref.listen(authControllerProvider, (_, _) => router.refresh());
  return router;
});
