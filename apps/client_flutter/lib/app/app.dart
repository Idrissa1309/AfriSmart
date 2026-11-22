import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/providers/auth_controller.dart';
import 'theme/tokens.dart';
import 'l10n/generated/app_localizations.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class AfriSmartApp extends ConsumerStatefulWidget {
  const AfriSmartApp({super.key});

  @override
  ConsumerState<AfriSmartApp> createState() => _AfriSmartAppState();
}

class _AfriSmartAppState extends ConsumerState<AfriSmartApp> {
  bool _authResolved = false;

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    ref.listen(authControllerProvider, (previous, next) {
      if (!_authResolved && !next.isLoading) {
        setState(() => _authResolved = true);
      }
    });

    if (!_authResolved) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: Scaffold(
          backgroundColor: AfColors.brandPrimaryDark,
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.eco, color: Colors.white, size: 48),
                const SizedBox(height: 16),
                Text(
                  'AfriSmart',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 24),
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    color: AfColors.brandPrimary,
                    strokeWidth: 3,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return MaterialApp.router(
      title: 'AfriSmart',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: router,
      locale: const Locale('fr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    );
  }
}
