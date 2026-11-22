import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/network/api_exception.dart';
import '../../../shared/widgets/af_app_logo.dart';
import '../../../shared/widgets/af_card.dart';
import '../providers/auth_controller.dart';

class AuthScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AfColors.page,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AfAppLogo(),
                  const SizedBox(height: 32),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AfColors.brandPrimaryDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AfColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  AfCard(child: child),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void listenAuthErrors(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) {
  ref.listen(authControllerProvider, (previous, next) {
    if (next.hasError && !next.isLoading && (previous == null || !previous.hasError)) {
      final error = next.error;
      final message = error is ApiException ? error.message : l10n.errorGeneric;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  });
}
