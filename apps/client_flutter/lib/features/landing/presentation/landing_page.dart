import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router/routes.dart';
import '../../../app/theme/tokens.dart';
import '../../../shared/widgets/af_app_logo.dart';
import '../../../shared/widgets/af_button.dart';
import '../../../shared/widgets/af_card.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AfColors.surface,
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _NavBar(l10n: l10n, onHome: _scrollToTop),
            _HeroSection(l10n: l10n),
            const SizedBox(height: 40),
            _Pillars(l10n: l10n),
            const SizedBox(height: 48),
            _ClosingSection(l10n: l10n),
            const SizedBox(height: 32),
            _FooterBand(l10n: l10n),
          ],
        ),
      ),
    );
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }
}

class _NavBar extends StatelessWidget {
  final AppLocalizations l10n;
  final VoidCallback onHome;

  const _NavBar({required this.l10n, required this.onHome});

  @override
  Widget build(BuildContext context) {
    final links = <(String, String)>[
      (l10n.navHome, '/'),
      (l10n.navAgriculture, Routes.agriculture),
      (l10n.navSante, Routes.sante),
      (l10n.navBotanique, Routes.botanique),
      (l10n.navAssistant, Routes.assistant),
    ];

    return Container(
      color: AfColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              const AfAppLogo(),
              const Spacer(),
              if (MediaQuery.sizeOf(context).width >= 1000)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (index, (label, route)) in links.indexed) ...[
                      TextButton(
                        onPressed: () => _open(context, route, index == 0),
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight:
                                index == 0 ? FontWeight.w700 : FontWeight.w500,
                            color: index == 0
                                ? AfColors.brandPrimary
                                : AfColors.textPrimary,
                          ),
                        ),
                      ),
                      if (index < links.length - 1)
                        const SizedBox(width: 4),
                    ],
                  ],
                ),
              const SizedBox(width: 12),
              AfButton(
                label: l10n.signIn,
                expanded: false,
                onPressed: () => context.go(Routes.login),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, String route, bool isHome) {
    if (isHome) {
      onHome();
      return;
    }
    context.push(route);
  }
}

class _HeroSection extends StatelessWidget {
  final AppLocalizations l10n;

  const _HeroSection({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AfColors.landingHero,
      child: Stack(
        children: [
          Positioned(
            left: -40,
            bottom: -20,
            child: Icon(
              Icons.spa_outlined,
              size: 180,
              color: AfColors.brandPrimary.withValues(alpha: 0.10),
            ),
          ),
          Positioned(
            left: 140,
            top: -30,
            child: Icon(
              Icons.eco_outlined,
              size: 110,
              color: AfColors.brandPrimary.withValues(alpha: 0.08),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1160),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 860;
                    final textColumn = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.appTitle,
                          style: const TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w800,
                            color: AfColors.brandPrimary,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.landingTitle,
                          style: const TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.w800,
                            height: 1.3,
                            color: AfColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l10n.landingSubtitle,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.5,
                            color: AfColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 14,
                          runSpacing: 12,
                          children: [
                            AfButton(
                              label: l10n.landingCtaStart,
                              expanded: false,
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
                    );
                    final photo = ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.asset(
                        'assets/images/hero_woman.jpg',
                        width: 400,
                        height: 320,
                        fit: BoxFit.cover,
                      ),
                    );
                    if (isWide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(child: textColumn),
                          const SizedBox(width: 32),
                          photo,
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        textColumn,
                        const SizedBox(height: 24),
                        Center(child: photo),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pillars extends StatelessWidget {
  final AppLocalizations l10n;

  const _Pillars({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1160),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 24,
            runSpacing: 16,
            children: [
              _pillarCard(
                l10n: l10n,
                icon: Icons.eco_outlined,
                title: l10n.pillarAgriculture,
                description: l10n.pillarAgricultureDesc,
              ),
              _pillarCard(
                l10n: l10n,
                icon: Icons.health_and_safety_outlined,
                title: l10n.pillarSante,
                description: l10n.pillarSanteDesc,
              ),
              _pillarCard(
                l10n: l10n,
                icon: Icons.local_florist_outlined,
                title: l10n.pillarBotanique,
                description: l10n.pillarBotaniqueDesc,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pillarCard({
    required AppLocalizations l10n,
    required IconData icon,
    required String title,
    required String description,
  }) {
    return SizedBox(
      width: 320,
      child: AfCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AfColors.brandPrimarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AfColors.brandPrimary, size: 30),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AfColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                height: 1.45,
                color: AfColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClosingSection extends StatelessWidget {
  final AppLocalizations l10n;

  const _ClosingSection({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final chips = [
      l10n.navAgriculture,
      l10n.navSante,
      l10n.navBotanique,
      l10n.chipIa,
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1160),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final height = constraints.maxWidth < 1000 ? 310.0 : 230.0;
                return SizedBox(
                  height: height,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                  Image.asset(
                    'assets/images/baobab_savanna.webp',
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xE60E362A),
                          Color(0x990E362A),
                          Colors.transparent,
                        ],
                        stops: [0.0, 0.55, 1.0],
                      ),
                    ),
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l10n.appTitle,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l10n.closingTitle,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.closingSubtitle,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            for (final chip in chips)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  chip,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AfColors.brandPrimaryDark,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
            },
            ),
          ),
        ),
      ),
    );
  }
}
class _FooterBand extends StatelessWidget {
  final AppLocalizations l10n;

  const _FooterBand({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AfColors.landingBand,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: Image.asset(
              'assets/images/footer_pattern.jpg',
              height: 64,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Text(
              '🇸🇳  ${l10n.landingTagline}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AfColors.brandPrimaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
