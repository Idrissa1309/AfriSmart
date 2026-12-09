import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router/routes.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/config/app_config.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/af_button.dart';
import '../../../shared/widgets/af_text_field.dart';
import '../providers/auth_controller.dart';
import 'auth_scaffold.dart';
import 'google_sign_in_button.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  bool _rememberMe = false;
  bool _hasAttemptedAuthentication = false;
  VoidCallback? _retryAction;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit(AppLocalizations l10n) {
    if (!_formKey.currentState!.validate()) return;
    _hasAttemptedAuthentication = true;
    _retryAction = () => _submit(l10n);
    ref
        .read(authControllerProvider.notifier)
        .login(
          identifier: _identifier.text.trim(),
          password: _password.text,
          rememberMe: _rememberMe,
        );
  }

  Future<void> _cancelAccountDeletion(AppLocalizations l10n) async {
    final controller = ref.read(authControllerProvider.notifier);
    final tokenController = TextEditingController(
      text: await controller.readDeletionCancellationToken() ?? '',
    );
    if (!mounted) {
      tokenController.dispose();
      return;
    }
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.profileCancelDeletionTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.profileCancelDeletionInstructions),
              const SizedBox(height: 12),
              TextField(
                controller: tokenController,
                decoration: InputDecoration(
                  labelText: l10n.profileDeleteAccountTokenLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(
                dialogContext,
              ).pop(tokenController.text.trim().isNotEmpty),
              child: Text(l10n.profileCancelDeletion),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;

      await controller.cancelAccountDeletion(tokenController.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profileCancelDeletionSuccess)),
        );
      }
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.code == 'VALIDATION'
                  ? l10n.profileCancelDeletionError
                  : error.message,
            ),
          ),
        );
      }
    } finally {
      tokenController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;
    listenAuthErrors(
      context,
      ref,
      l10n,
      shouldShow: () => _hasAttemptedAuthentication,
      onRetry: () => _retryAction,
    );

    return AuthScaffold(
      title: l10n.loginWelcome,
      subtitle: l10n.loginSubtitle,
      bottomImage: 'assets/images/auth_savanna.jpg',
      googleButton: AppConfig.googleOAuthEnabled
          ? GoogleAuthButton(
              enabled: true,
              isLoading: isLoading,
              onIdToken: (idToken) {
                _hasAttemptedAuthentication = true;
                _retryAction = null;
                return ref
                    .read(authControllerProvider.notifier)
                    .loginWithGoogle(idToken: idToken, acceptTerms: false);
              },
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
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(l10n),
              validator: Validators.password,
            ),
          ],
        ),
      ),
      belowFields: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: _rememberMe,
                  onChanged: (value) =>
                      setState(() => _rememberMe = value ?? false),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n.rememberMe,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AfColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => context.go(Routes.forgotPassword),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                child: Text(
                  l10n.forgotPasswordLink,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AfColors.brandPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: AfButton(
              label: l10n.signIn,
              loading: isLoading,
              onPressed: () => _submit(l10n),
            ),
          ),
        ],
      ),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  l10n.noAccountQuestion,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AfColors.textSecondary,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.go(Routes.register),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                child: Text(
                  l10n.createAccount,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AfColors.brandPrimary,
                  ),
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () => _cancelAccountDeletion(l10n),
            child: Text(l10n.profileCancelDeletion),
          ),
        ],
      ),
    );
  }
}
