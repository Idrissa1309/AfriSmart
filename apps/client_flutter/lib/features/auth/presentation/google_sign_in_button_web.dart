import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_web/web_only.dart' as google_sign_in_web;

import '../../../core/config/app_config.dart';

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
    clientId: AppConfig.googleOAuthClientId,
  );
  late final StreamSubscription<GoogleSignInAccount?> _subscription;
  bool _isSigningIn = false;

  @override
  void initState() {
    super.initState();
    _subscription = _googleSignIn.onCurrentUserChanged.listen(_handleAccount);
  }

  Future<void> _handleAccount(GoogleSignInAccount? account) async {
    if (account == null || _isSigningIn || widget.isLoading) return;
    _isSigningIn = true;
    try {
      final idToken = (await account.authentication).idToken;
      if (idToken == null || idToken.isEmpty) {
        throw StateError('Google did not return an ID token.');
      }
      await widget.onIdToken(idToken);
    } catch (error) {
      widget.onError(error);
    } finally {
      _isSigningIn = false;
    }
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: widget.enabled ? 1 : 0.5,
      child: IgnorePointer(
        ignoring: !widget.enabled || widget.isLoading || _isSigningIn,
        child: SizedBox(
          width: double.infinity,
          height: 44,
          child: google_sign_in_web.renderButton(
            configuration: google_sign_in_web.GSIButtonConfiguration(
              theme: google_sign_in_web.GSIButtonTheme.outline,
              size: google_sign_in_web.GSIButtonSize.large,
              text: google_sign_in_web.GSIButtonText.continueWith,
              shape: google_sign_in_web.GSIButtonShape.rectangular,
              minimumWidth: 320,
              locale: 'fr',
            ),
          ),
        ),
      ),
    );
  }
}
