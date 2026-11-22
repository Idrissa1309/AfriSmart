import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router/routes.dart';
import '../../../app/theme/tokens.dart';
import '../../../shared/widgets/af_app_logo.dart';
import '../../../shared/widgets/af_button.dart';
import '../../../shared/widgets/af_card.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AfColors.page,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: AfColors.surface,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  children: [
                    const AfAppLogo(),
                    const Spacer(),
                    TextButton(
                      onPressed: () => context.go(Routes.login),
                      child: Text(l10n.signIn),
                    ),
                    const SizedBox(width: 8),
                    AfButton(
                      label: l10n.signUp,
                      expanded: false,
                      onPressed: () => context.go(Routes.register),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 56),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        Text(
                          l10n.landingTitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                            color: AfColors.brandPrimaryDark,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.landingSubtitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 17,
                            height: 1.5,
                            color: AfColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 32),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 16,
                          runSpacing: 12,
                          children: [
                            AfButton(
                              label: l10n.landingCtaStart,
                              expanded: false,
                              icon: Icons.arrow_forward,
                              onPressed: () => context.go(Routes.register),
                            ),
                            AfButton(
                              label: l10n.landingCtaLearn,
                              expanded: false,
                              variant: AfButtonVariant.outline,
                              onPressed: () => context.go(Routes.login),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 56),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 16,
                runSpacing: 16,
                children: [
                  _pillarCard(
                    icon: Icons.agriculture_outlined,
                    iconColor: AfColors.brandPrimary,
                    iconBackground: AfColors.brandPrimarySoft,
                    title: l10n.pillarAgriculture,
                    description: l10n.pillarAgricultureDesc,
                  ),
                  _pillarCard(
                    icon: Icons.favorite_outline,
                    iconColor: AfColors.accentHealth,
                    iconBackground: AfColors.accentHealthSoft,
                    title: l10n.pillarSante,
                    description: l10n.pillarSanteDesc,
                  ),
                  _pillarCard(
                    icon: Icons.local_florist_outlined,
                    iconColor: AfColors.accentBotany,
                    iconBackground: AfColors.accentBotanySoft,
                    title: l10n.pillarBotanique,
                    description: l10n.pillarBotaniqueDesc,
                  ),
                ],
              ),
              const SizedBox(height: 56),
              Container(
                color: AfColors.landingBand,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                child: Text(
                  l10n.landingTagline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AfColors.brandPrimaryDark,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pillarCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBackground,
    required String title,
    required String description,
  }) {
    return SizedBox(
      width: 280,
      child: AfCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 26),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AfColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AfColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
