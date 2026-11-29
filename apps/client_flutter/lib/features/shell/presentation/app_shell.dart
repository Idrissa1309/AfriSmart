import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router/routes.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/af_app_logo.dart';
import '../../../shared/widgets/af_confirm_dialog.dart';
import '../../auth/providers/auth_controller.dart';
import '../../botany/data/botany_dto.dart';
import '../../botany/providers/botany_providers.dart';
import '../../health/data/health_dto.dart';
import '../../health/providers/health_providers.dart';
import '../../notifications/data/notification_dto.dart';
import '../../notifications/providers/notifications_providers.dart';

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
                _SideNavItem(
                  icon: Icons.logout,
                  label: l10n.navLogout,
                  active: false,
                  danger: true,
                  onTap: () => _logout(context, ref),
                ),
                const Spacer(),
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AfColors.brandPrimaryDeep,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          'Ensemble, cultivons un avenir plus serein.',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          'assets/images/africa_art.jpg',
                          width: 56,
                          height: 48,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                  ),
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
                        child: _TopSearchField(label: l10n.searchHint),
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        tooltip: l10n.notificationsTitle,
                        onPressed: () => _openNotifications(context),
                        icon: const Icon(
                          Icons.notifications_none,
                          color: AfColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 4),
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

  Future<void> _openNotifications(BuildContext context) {
    return showNotificationsSheet(context);
  }
}

Future<void> showNotificationsSheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AfRadii.card)),
    ),
    builder: (_) => const _NotificationsSheet(),
  );
}

class _NotificationsSheet extends ConsumerWidget {
  const _NotificationsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final notifications = ref.watch(notificationsProvider);
    final unreadCount = notifications.valueOrNull
            ?.where((notification) => notification.readAt == null)
            .length ??
        0;

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.72,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.notificationsTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AfColors.textPrimary,
                      ),
                    ),
                  ),
                  if (unreadCount > 0)
                    TextButton(
                      onPressed: () => _markAllRead(context, ref),
                      child: Text(l10n.notificationsMarkAllRead),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: notifications.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(
                    child: Text(
                      '${l10n.notificationsLoadError}\n$error',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  data: (items) => items.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.notifications_none,
                                size: 32,
                                color: AfColors.textSecondary,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.notificationsEmpty,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AfColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, index) => _notificationTile(
                            context,
                            ref,
                            l10n,
                            items[index],
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _notificationTile(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    NotificationDto notification,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        notification.readAt == null
            ? Icons.notifications_active_outlined
            : Icons.notifications_none,
        color: notification.readAt == null
            ? AfColors.brandPrimary
            : AfColors.textSecondary,
      ),
      title: Text(
        notification.title,
        style: TextStyle(
          fontWeight: notification.readAt == null
              ? FontWeight.w700
              : FontWeight.w500,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(notification.body),
          const SizedBox(height: 4),
          Text(
            formatDate(notification.createdAt.toLocal()),
            style: const TextStyle(
              fontSize: 12,
              color: AfColors.textSecondary,
            ),
          ),
        ],
      ),
      onTap: notification.readAt == null
          ? () => _markRead(context, ref, notification.id)
          : null,
    );
  }

  Future<void> _markRead(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    try {
      await ref.read(notificationsRepositoryProvider).markRead(id);
      ref.invalidate(notificationsProvider);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
  }

  Future<void> _markAllRead(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(notificationsRepositoryProvider).markAllRead();
      ref.invalidate(notificationsProvider);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    }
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

class _TopSearchField extends StatelessWidget {
  final String label;

  const _TopSearchField({required this.label});

  @override
  Widget build(BuildContext context) {
    return TextField(
      readOnly: true,
      onTap: () => _openGlobalSearch(context, label),
      decoration: InputDecoration(
        hintText: label,
        prefixIcon: const Icon(
          Icons.search,
          size: 20,
          color: AfColors.textSecondary,
        ),
        filled: true,
        fillColor: AfColors.page,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: AfColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
          borderSide: const BorderSide(color: AfColors.border),
        ),
      ),
    );
  }

  Future<void> _openGlobalSearch(BuildContext context, String label) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AfRadii.card)),
      ),
      builder: (context) => _GlobalSearchSheet(label: label),
    );
  }
}

class _GlobalSearchSheet extends ConsumerStatefulWidget {
  final String label;

  const _GlobalSearchSheet({required this.label});

  @override
  ConsumerState<_GlobalSearchSheet> createState() =>
      _GlobalSearchSheetState();
}

class _GlobalSearchSheetState extends ConsumerState<_GlobalSearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final plants = _query.trim().length < 2
        ? const AsyncValue<List<BotanicalPlant>>.loading()
        : ref.watch(botanicalPlantsProvider(
            (category: '', region: '', query: _query.trim()),
          ));
    final diseases = _query.trim().length < 2
        ? const AsyncValue<List<HealthDisease>>.loading()
        : ref.watch(healthDiseasesProvider((category: '', query: _query.trim())));

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SizedBox(
        height: 520,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: TextField(
                autofocus: true,
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 20,
                    color: AfColors.textSecondary,
                  ),
                  suffixIcon: IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close,
                      size: 20,
                      color: AfColors.textSecondary,
                    ),
                  ),
                  hintText: widget.label,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: const BorderSide(color: AfColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: const BorderSide(color: AfColors.border),
                  ),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: [
                  plants.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (results) => results.isEmpty
                        ? const SizedBox.shrink()
                        : _section(
                            title: l10n.navBotanique,
                            items: [
                              for (final plant in results.take(5))
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  dense: true,
                                  leading: const Icon(
                                    Icons.eco_outlined,
                                    color: AfColors.accentBotany,
                                  ),
                                  title: Text(
                                    plant.commonName ?? plant.scientificName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    plant.scientificName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    context.push(
                                      '/app/botanique/plante/${plant.slug}',
                                    );
                                  },
                                ),
                            ],
                          ),
                  ),
                  diseases.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (results) => results.isEmpty
                        ? const SizedBox.shrink()
                        : _section(
                            title: l10n.navSante,
                            items: [
                              for (final disease in results.take(5))
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  dense: true,
                                  leading: const Icon(
                                    Icons.favorite_outline,
                                    color: AfColors.accentHealth,
                                  ),
                                  title: Text(
                                    disease.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    disease.summary,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    context.push(
                                      '/app/sante/maladie/${disease.slug}',
                                    );
                                  },
                                ),
                            ],
                          ),
                  ),
                  if (_query.trim().length >= 2 &&
                      (plants.value?.isEmpty ?? false) &&
                      (diseases.value?.isEmpty ?? false))
                    Padding(
                      padding: const EdgeInsets.only(top: 32),
                      child: Center(
                        child: Text(
                          l10n.noResults,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AfColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section({
    required String title,
    required List<Widget> items,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AfColors.textSecondary,
            ),
          ),
        ),
        ...items,
      ],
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
