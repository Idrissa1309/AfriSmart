import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';

enum AfButtonVariant { primary, dark, outline, danger }

class AfButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final AfButtonVariant variant;
  final bool expanded;
  final IconData? icon;

  const AfButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.variant = AfButtonVariant.primary,
    this.expanded = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isOutlined =
        variant == AfButtonVariant.outline || variant == AfButtonVariant.danger;
    final foreground = switch (variant) {
      AfButtonVariant.primary => Colors.white,
      AfButtonVariant.dark => Colors.white,
      AfButtonVariant.outline => AfColors.brandPrimary,
      AfButtonVariant.danger => AfColors.error,
    };
    final background = switch (variant) {
      AfButtonVariant.primary => AfColors.brandPrimary,
      AfButtonVariant.dark => AfColors.brandPrimaryDark,
      _ => Colors.transparent,
    };
    final side = switch (variant) {
      AfButtonVariant.outline => const BorderSide(color: AfColors.brandPrimary),
      AfButtonVariant.danger => const BorderSide(color: AfColors.error),
      _ => BorderSide.none,
    };
    final style = (isOutlined ? OutlinedButton.styleFrom : ElevatedButton.styleFrom)
        .call(
      foregroundColor: foreground,
      backgroundColor: isOutlined ? Colors.transparent : background,
      side: isOutlined ? side : null,
      minimumSize: const Size(64, 52),
      shape: const StadiumBorder(),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    );
    final buttonChild = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.4, color: foreground),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
              Text(label),
            ],
          );
    final button = isOutlined
        ? OutlinedButton(
            onPressed: loading ? null : onPressed,
            style: style,
            child: buttonChild,
          )
        : ElevatedButton(
            onPressed: loading ? null : onPressed,
            style: style,
            child: buttonChild,
          );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
