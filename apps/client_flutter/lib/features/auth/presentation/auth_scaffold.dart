import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/api_exception.dart';
import '../../../shared/widgets/af_app_logo.dart';
import '../data/auth_repository.dart';
import '../providers/auth_controller.dart';

class AuthScaffold extends ConsumerWidget {
  final String title;
  final String subtitle;
  final Widget formFields;
  final Widget belowFields;
  final Widget footer;
  final String bottomImage;
  final Widget? googleButton;

  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.formFields,
    required this.belowFields,
    required this.footer,
    required this.bottomImage,
    this.googleButton,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final l10n = AppLocalizations.of(context)!;
    final restoreError = authState.error is SessionRestoreFailure
        ? (authState.error as SessionRestoreFailure).cause
        : null;

    return Scaffold(
      backgroundColor: AfColors.pageBlue,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AfColors.surface,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 32,
                          offset: Offset(0, 16),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
                            child: Column(
                              children: [
                                const Center(child: AfAppLogo()),
                                const SizedBox(height: 20),
                                Text(
                                  title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    color: AfColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  subtitle,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AfColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (restoreError != null)
                            Container(
                              margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AfColors.error.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AfColors.error.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _authErrorMessage(restoreError, l10n),
                                      style: const TextStyle(
                                        color: AfColors.error,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        ref.invalidate(authControllerProvider),
                                    child: Text(l10n.healthRetry),
                                  ),
                                ],
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFAFBFA),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: AfColors.border),
                              ),
                              child: formFields,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                            child: belowFields,
                          ),
                          if (googleButton != null) ...[
                            const _SocialDivider(),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                              child: googleButton!,
                            ),
                          ],
                          const SizedBox(height: 20),
                          Image.asset(
                            bottomImage,
                            width: double.infinity,
                            height: 88,
                            fit: BoxFit.cover,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  footer,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialDivider extends StatelessWidget {
  const _SocialDivider();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Row(
        children: [
          const Expanded(child: Divider(color: AfColors.border)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              l10n.orContinueWith,
              style: const TextStyle(
                fontSize: 12,
                color: AfColors.textSecondary,
              ),
            ),
          ),
          const Expanded(child: Divider(color: AfColors.border)),
        ],
      ),
    );
  }
}

void listenAuthErrors(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n, {
  bool Function()? shouldShow,
  VoidCallback? Function()? onRetry,
}) {
  ref.listen(authControllerProvider, (previous, next) {
    if (next.hasError &&
        !next.isLoading &&
        next.error is! SessionRestoreFailure &&
        next.error is! AccountCreatedLoginFailure &&
        (previous == null || !previous.hasError) &&
        (shouldShow == null || shouldShow())) {
      final error = next.error;
      final message = _authErrorMessage(error, l10n);
      final retry = onRetry?.call();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            action:
                error is ApiException &&
                    const {
                      'NETWORK',
                      'TIMEOUT',
                      'API_UNAVAILABLE',
                    }.contains(error.code) &&
                    retry != null
                ? SnackBarAction(label: l10n.authRetryAction, onPressed: retry)
                : null,
          ),
        );
    }
  });
}

String _authErrorMessage(Object? error, AppLocalizations l10n) {
  if (error is AppConfigurationException) {
    return l10n.authConfigurationError;
  }
  if (error is! ApiException) return l10n.errorGeneric;

  return switch (error.code) {
    'NETWORK' => l10n.authNetworkError,
    'TIMEOUT' => l10n.authTimeoutError,
    'API_UNAVAILABLE' => l10n.authServiceUnavailable,
    'TLS_CONFIGURATION' || 'APP_CONFIGURATION' => l10n.authConfigurationError,
    _ => error.message,
  };
}
