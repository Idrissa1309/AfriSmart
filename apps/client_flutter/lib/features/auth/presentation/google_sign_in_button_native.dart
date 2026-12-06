import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/config/app_config.dart';
import '../../../app/theme/tokens.dart';

class GoogleAuthButton extends StatefulWidget {
  const GoogleAuthButton({
    super.key,
    required this.enabled,
    required this.isLoading,
    required this.onIdToken,
    required this.onError,
  });

  final bool enabled;
  final bool isLoading;
  final Future<void> Function(String idToken) onIdToken;
  final ValueChanged<Object> onError;

  @override
  State<GoogleAuthButton> createState() => _GoogleAuthButtonState();
}

class _GoogleAuthButtonState extends State<GoogleAuthButton> {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: const ['email'],
    serverClientId: AppConfig.googleOAuthClientId,
  );
  bool _isSigningIn = false;

  Future<void> _signIn() async {
    if (!widget.enabled || _isSigningIn || widget.isLoading) return;
    setState(() => _isSigningIn = true);
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) return;
      final idToken = (await account.authentication).idToken;
      if (idToken == null || idToken.isEmpty) {
        throw StateError('Google did not return an ID token.');
      }
      await widget.onIdToken(idToken);
    } catch (error) {
      widget.onError(error);
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = widget.isLoading || _isSigningIn;
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: isLoading || !widget.enabled ? null : _signIn,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
          side: const BorderSide(color: AfColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/icon_google.png',
                    width: 22,
                    height: 22,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Google',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AfColors.textPrimary,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
