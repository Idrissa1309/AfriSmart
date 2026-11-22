import 'package:flutter/material.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../shared/widgets/af_empty_state.dart';

enum AfModule { agriculture, sante, botanique, assistant }

class ModulePlaceholderPage extends StatelessWidget {
  final AfModule module;

  const ModulePlaceholderPage.agriculture({super.key}) : module = AfModule.agriculture;
  const ModulePlaceholderPage.sante({super.key}) : module = AfModule.sante;
  const ModulePlaceholderPage.botanique({super.key}) : module = AfModule.botanique;
  const ModulePlaceholderPage.assistant({super.key}) : module = AfModule.assistant;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final (String title, String subtitle, IconData icon, Color accent) =
        switch (module) {
          AfModule.agriculture => (
              l10n.navAgriculture,
              l10n.pillarAgricultureDesc,
              Icons.agriculture_outlined,
              AfColors.brandPrimary,
            ),
          AfModule.sante => (
              l10n.navSante,
              l10n.pillarSanteDesc,
              Icons.favorite_outline,
              AfColors.accentHealth,
            ),
          AfModule.botanique => (
              l10n.navBotanique,
              l10n.pillarBotaniqueDesc,
              Icons.local_florist_outlined,
              AfColors.accentBotany,
            ),
          AfModule.assistant => (
              l10n.navAssistant,
              l10n.pillarBotaniqueDesc,
              Icons.smart_toy_outlined,
              AfColors.accentAi,
            ),
        };

    return Scaffold(
      backgroundColor: AfColors.page,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: accent, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AfColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 15,
                  color: AfColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: AfEmptyState(
                  icon: icon,
                  message: l10n.phaseUpcoming,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
