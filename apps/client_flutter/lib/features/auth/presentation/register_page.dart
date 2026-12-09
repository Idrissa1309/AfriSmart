import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router/routes.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/config/app_config.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/af_button.dart';
import '../../../shared/widgets/af_text_field.dart';
import '../data/auth_repository.dart';
import '../providers/auth_controller.dart';
import 'auth_scaffold.dart';
import 'google_sign_in_button.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _acceptTerms = false;
  VoidCallback? _retryAction;

  @override
  void dispose() {
    _fullName.dispose();
    _identifier.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez accepter les conditions d'utilisation."),
        ),
      );
      return;
    }
    _retryAction = _submit;
    ref
        .read(authControllerProvider.notifier)
        .register(
          fullName: _fullName.text.trim(),
          identifier: _identifier.text.trim(),
          password: _password.text,
          acceptTerms: _acceptTerms,
        );
  }

  void _retryLoginAfterRegistration() {
    _retryAction = _retryLoginAfterRegistration;
    ref
        .read(authControllerProvider.notifier)
        .login(
          identifier: _identifier.text.trim(),
          password: _password.text,
          rememberMe: false,
        );
  }

  Future<void> _signInWithGoogle(String idToken) {
    _retryAction = null;
    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Veuillez accepter les conditions d'utilisation."),
        ),
      );
      return Future<void>.value();
    }
    return ref
        .read(authControllerProvider.notifier)
        .loginWithGoogle(idToken: idToken, acceptTerms: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;
    final accountCreatedLoginFailed =
        authState.error is AccountCreatedLoginFailure;
    listenAuthErrors(context, ref, l10n, onRetry: () => _retryAction);

    return AuthScaffold(
      title: l10n.registerTitle,
      subtitle: l10n.registerSubtitle,
      bottomImage: 'assets/images/auth_village.jpg',
      googleButton: AppConfig.googleOAuthEnabled
          ? GoogleAuthButton(
              enabled: _acceptTerms,
              isLoading: isLoading,
              onIdToken: _signInWithGoogle,
              onError: (_) => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Connexion Google impossible.')),
              ),
            )
          : null,
      formFields: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AfTextField(
              label: l10n.fieldFullName,
              controller: _fullName,
              showLabelAbove: false,
              prefixIcon: Icons.person_outline,
              textInputAction: TextInputAction.next,
              validator: Validators.fullName,
            ),
            const SizedBox(height: 14),
            AfTextField(
              label: l10n.fieldEmailPhone,
              controller: _identifier,
              showLabelAbove: false,
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: Validators.identifier,
            ),
            const SizedBox(height: 14),
            AfTextField(
              label: l10n.fieldPassword,
              controller: _password,
              showLabelAbove: false,
              obscureText: true,
              prefixIcon: Icons.lock_outline,
              textInputAction: TextInputAction.next,
              validator: Validators.password,
            ),
            const SizedBox(height: 14),
            AfTextField(
              label: l10n.fieldConfirmPassword,
              controller: _confirm,
              showLabelAbove: false,
              obscureText: true,
              prefixIcon: Icons.how_to_reg_outlined,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Confirmez votre mot de passe';
                }
                if (value != _password.text) {
                  return 'Les mots de passe ne correspondent pas';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      belowFields: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (accountCreatedLoginFailed) ...[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AfColors.accentWarningSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AfColors.accentWarning),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.registerAccountCreatedLoginFailed,
                    style: const TextStyle(color: AfColors.textPrimary),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _retryLoginAfterRegistration,
                      child: Text(l10n.registerRetryLogin),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: _acceptTerms,
                  onChanged: (value) =>
                      setState(() => _acceptTerms = value ?? false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.acceptTerms,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AfColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: AfButton(
              label: l10n.signUp,
              loading: isLoading,
              onPressed: accountCreatedLoginFailed ? null : _submit,
            ),
          ),
        ],
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              l10n.haveAccountQuestion,
              style: const TextStyle(
                fontSize: 14,
                color: AfColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => context.go(Routes.login),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 4),
            ),
            child: Text(
              l10n.signIn,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AfColors.brandPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
