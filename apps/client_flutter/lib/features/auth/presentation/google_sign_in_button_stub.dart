import 'package:flutter/material.dart';

class GoogleAuthButton extends StatelessWidget {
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
  Widget build(BuildContext context) => const SizedBox.shrink();
}
