import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router/routes.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/af_button.dart';
import '../../../shared/widgets/af_text_field.dart';
import '../providers/auth_repository_provider.dart';
import 'auth_scaffold.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _requestFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _token = TextEditingController();
  final _newPassword = TextEditingController();
  bool _busy = false;
  bool _resetStep = false;
  String? _devToken;

  @override
  void dispose() {
    _identifier.dispose();
    _token.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  Future<void> _requestToken() async {
    if (!_requestFormKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final result = await ref
          .read(authRepositoryProvider)
          .forgotPassword(_identifier.text.trim());
      if (!mounted) return;
      final devToken = result.devToken;
      setState(() {
        _resetStep = true;
        _devToken = devToken;
        if (devToken != null) _token.text = devToken;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message)),
      );
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    if (!_resetFormKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).resetPassword(
            token: _token.text.trim(),
            newPassword: _newPassword.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.resetSuccess)),
      );
      context.go(Routes.login);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final form = _resetStep ? _buildResetForm(l10n) : _buildRequestForm(l10n);

    return AuthScaffold(
      title: l10n.forgotTitle,
      subtitle: l10n.forgotSubtitle,
      bottomImage: 'assets/images/auth_savanna.jpg',
      formFields: form,
      belowFields: const SizedBox.shrink(),
      footer: Center(
        child: TextButton(
          onPressed: () => context.go(Routes.login),
          child: Text(l10n.signIn),
        ),
      ),
    );
  }

  Widget _buildRequestForm(AppLocalizations l10n) {
    return Form(
      key: _requestFormKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AfTextField(
            label: l10n.fieldEmailPhone,
            controller: _identifier,
            showLabelAbove: false,
            prefixIcon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _requestToken(),
            validator: Validators.identifier,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: AfButton(
              label: l10n.sendResetToken,
              loading: _busy,
              onPressed: _requestToken,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResetForm(AppLocalizations l10n) {
    return Form(
      key: _resetFormKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_devToken != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AfColors.accentWarningSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                l10n.forgotDevTokenHint,
                style: const TextStyle(
                  fontSize: 12,
                  color: AfColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          AfTextField(
            label: l10n.fieldResetToken,
            controller: _token,
            showLabelAbove: false,
            prefixIcon: Icons.key_outlined,
            textInputAction: TextInputAction.next,
            validator: Validators.notEmpty,
          ),
          const SizedBox(height: 16),
          AfTextField(
            label: l10n.fieldNewPassword,
            controller: _newPassword,
            showLabelAbove: false,
            obscureText: true,
            prefixIcon: Icons.lock_outline,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _resetPassword(),
            validator: Validators.password,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: AfButton(
              label: l10n.resetSubmit,
              loading: _busy,
              onPressed: _resetPassword,
            ),
          ),
        ],
      ),
    );
  }
}
