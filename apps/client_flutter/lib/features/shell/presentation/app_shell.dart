import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router/routes.dart';
import '../../../app/theme/tokens.dart';
import '../../../shared/widgets/af_app_logo.dart';
import '../../../shared/widgets/af_confirm_dialog.dart';
import '../../auth/providers/auth_controller.dart';

class AppShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= AfBreakpoints.desktop) {
      return _DesktopShell(navigationShell: navigationShell);
    }
    return _MobileShell(navigationShell: navigationShell);
  }
}

class _ShellNav {
  static List<(IconData, String, String)> destinations(AppLocalizations l10n) => [
        (Icons.space_dashboard_outlined, l10n.navDashboard, Routes.dashboard),
        (Icons.agriculture_outlined, l10n.navAgriculture, Routes.agriculture),
        (Icons.favorite_outline, l10n.navSante, Routes.sante),
        (Icons.local_florist_outlined, l10n.navBotanique, Routes.botanique),
        (Icons.smart_toy_outlined, l10n.navAssistant, Routes.assistant),
      ];
}

class _DesktopShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const _DesktopShell({required this.navigationShell});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await AfConfirmDialog.show(
      context,
      title: l10n.logoutConfirmTitle,
      body: l10n.logoutConfirmBody,
      confirmLabel: l10n.logout,
      cancelLabel: l10n.cancel,
      danger: true,
    );
    if (confirmed && context.mounted) {
      await ref.read(authControllerProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authControllerProvider).value;
    final name = user?.fullName ?? '';
    final firstName = name.split(' ').first;
    final destinations = _ShellNav.destinations(l10n);
    final isAdmin = (user?.roles ?? const []).contains('admin');

    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 264,
            color: AfColors.brandPrimaryDark,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 24, 20, 24),
                  child: AfAppLogo(dark: true),
                ),
                for (final (index, item) in destinations.indexed)
                  _SideNavItem(
                    icon: item.$1,
                    label: item.$2,
                    active: navigationShell.currentIndex == index,
                    onTap: () => navigationShell.goBranch(
                      index,
                      initialLocation: index == navigationShell.currentIndex,
                    ),
                  ),
                if (isAdmin) ...[
                  const Divider(color: Colors.white24, indent: 20, endIndent: 20),
                  _SideNavItem(
                    icon: Icons.admin_panel_settings_outlined,
                    label: l10n.adminTitle,
                    active: false,
                    onTap: () => context.push(Routes.administration),
                  ),
                ],
                const Divider(color: Colors.white24, indent: 20, endIndent: 20),
                _SideNavItem(
                  icon: Icons.person_outline,
                  label: l10n.navProfile,
                  active: false,
                  onTap: () => context.go(Routes.profile),
                ),
                _SideNavItem(
                  icon: Icons.settings_outlined,
                  label: l10n.navSettings,
                  active: false,
                  onTap: () => context.go(Routes.settings),
                ),
                const Spacer(),
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.volunteer_activism_outlined,
                          color: AfColors.brandPrimarySoft, size: 24),
                      const SizedBox(height: 8),
                      const Text(
                        'Ensemble, cultivons un avenir plus serein.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.landingTagline,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                _SideNavItem(
                  icon: Icons.logout,
                  label: l10n.navLogout,
                  active: false,
                  danger: true,
                  onTap: () => _logout(context, ref),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 72,
                  color: AfColors.surface,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          name.isEmpty
                              ? l10n.navDashboard
                              : l10n.dashboardGreeting(firstName),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AfColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 16),
                      InkWell(
                        onTap: () => context.go(Routes.profile),
                        borderRadius: BorderRadius.circular(20),
                        child: _Avatar(fullName: name),
                      ),
                    ],
                  ),
                ),
                Expanded(child: navigationShell),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SideNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final bool danger;
  final VoidCallback onTap;

  const _SideNavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = danger
        ? const Color(0xFFE08A8A)
        : active
            ? Colors.white
            : Colors.white70;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: active ? Colors.white.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String fullName;

  const _Avatar({required this.fullName});

  @override
  Widget build(BuildContext context) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    final initials = parts
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    return CircleAvatar(
      radius: 18,
      backgroundColor: AfColors.brandPrimarySoft,
      child: Text(
        initials.isEmpty ? '?' : initials,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AfColors.brandPrimaryDark,
        ),
      ),
    );
  }
}

class _MobileShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const _MobileShell({required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final destinations = _ShellNav.destinations(l10n);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: [
          for (final (icon, label, _) in destinations)
            NavigationDestination(icon: Icon(icon), label: label),
        ],
      ),
    );
  }
}
