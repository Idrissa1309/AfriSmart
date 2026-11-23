import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/network/api_exception.dart';
import '../../../shared/widgets/af_app_logo.dart';
import '../providers/auth_controller.dart';

class AuthScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget formFields;
  final Widget belowFields;
  final Widget footer;
  final String bottomImage;

  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.formFields,
    required this.belowFields,
    required this.footer,
    required this.bottomImage,
  });

  @override
  Widget build(BuildContext context) {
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
                            padding:
                                const EdgeInsets.fromLTRB(24, 28, 24, 16),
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
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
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
                          const _SocialDivider(),
                          const _SocialButtons(),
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

class _SocialButtons extends StatelessWidget {
  const _SocialButtons();

  Future<void> _notAvailable(BuildContext context, String provider) async {
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$provider — ${l10n.comingSoon}')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
      child: Row(
        children: [
          Expanded(
            child: _SocialButton(
              icon: 'assets/images/icon_google.png',
              label: 'Google',
              onTap: () => _notAvailable(context, 'Google'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _SocialButton(
              icon: 'assets/images/icon_facebook.png',
              label: 'Facebook',
              onTap: () => _notAvailable(context, 'Facebook'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;

  const _SocialButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
        side: const BorderSide(color: AfColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(icon, width: 22, height: 22),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AfColors.textPrimary,
            ),
          ),
        ],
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
