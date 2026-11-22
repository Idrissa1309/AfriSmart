import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';

class AfAppLogo extends StatelessWidget {
  final bool dark;

  const AfAppLogo({super.key, this.dark = false});

  @override
  Widget build(BuildContext context) {
    final foreground = dark ? Colors.white : AfColors.textPrimary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: dark ? Colors.white.withValues(alpha: 0.14) : AfColors.brandPrimarySoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.eco, color: AfColors.brandPrimary, size: 24),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            'AfriSmart',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: foreground,
              letterSpacing: -0.5,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );
  }
}
