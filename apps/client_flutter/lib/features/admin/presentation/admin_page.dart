import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/af_button.dart';
import '../../../shared/widgets/af_empty_state.dart';
import '../../../shared/widgets/af_text_field.dart';
import '../../auth/data/dto.dart';
import '../../shell/presentation/app_shell.dart';
import '../providers/admin_providers.dart';

const _roleCodes = ['user', 'contributor', 'expert', 'admin'];

String roleLabel(AppLocalizations l10n, String code) => switch (code) {
      'user' => l10n.adminRoleUser,
      'contributor' => l10n.adminRoleContributor,
      'expert' => l10n.adminRoleExpert,
      'admin' => l10n.adminRoleAdmin,
      _ => code,
    };

enum _AdminTab { utilisateurs, contenus, statistiques, parametres }

class AdminPage extends ConsumerStatefulWidget {
  const AdminPage({super.key});

  @override
  ConsumerState<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends ConsumerState<AdminPage> {
  _AdminTab _tab = _AdminTab.utilisateurs;

  Future<void> _showNewUserDialog() async {
    final l10n = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.adminNewUser),
        content: Text(l10n.adminRegisterHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AfColors.page,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.adminTitle,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: AfColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.adminSubtitle,
                              style: const TextStyle(
                                fontSize: 15,
                                color: AfColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Text(
                                '${l10n.dashboardToday}, ${formatDate(DateTime.now())}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AfColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                tooltip: l10n.notificationsTitle,
                                onPressed: () => showNotificationsSheet(context),
                                icon: const Icon(
                                  Icons.notifications_none,
                                  color: AfColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          Material(
                            color: AfColors.brandPrimary,
                            borderRadius: BorderRadius.circular(999),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: _showNewUserDialog,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 12,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.add,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      l10n.adminNewUser,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _AdminTabBar(
              active: _tab,
              onSelect: (value) => setState(() => _tab = value),
              trailing: _AdminSearchField(visible: _tab == _AdminTab.utilisateurs),
            ),
            Expanded(
              child: switch (_tab) {
                _AdminTab.utilisateurs => const _UsersTable(),
                _ => Center(
                    child: AfEmptyState(
                      icon: Icons.construction_outlined,
                      message: l10n.modulePlaceholderTitle,
                    ),
                  ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminSearchField extends ConsumerWidget {
  final bool visible;

  const _AdminSearchField({required this.visible});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!visible) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: 280,
      child: AfTextField(
        label: l10n.adminSearchHint,
        prefixIcon: Icons.search,
        onChanged: (value) =>
            ref.read(adminUsersQueryProvider.notifier).state = value.trim(),
      ),
    );
  }
}

class _AdminTabBar extends StatelessWidget {
  final _AdminTab active;
  final ValueChanged<_AdminTab> onSelect;
  final Widget trailing;

  const _AdminTabBar({
    required this.active,
    required this.onSelect,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tabs = {
      _AdminTab.utilisateurs: l10n.adminTabUsers,
      _AdminTab.contenus: l10n.adminTabContents,
      _AdminTab.statistiques: l10n.adminTabStats,
      _AdminTab.parametres: l10n.navSettings,
    };

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final entry in tabs.entries)
                      Flexible(
                        child: GestureDetector(
                          onTap: () => onSelect(entry.key),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            foregroundDecoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: entry.key == active
                                      ? AfColors.brandPrimary
                                      : Colors.transparent,
                                  width: 3,
                                ),
                              ),
                            ),
                            child: Text(
                              entry.value,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: entry.key == active
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: entry.key == active
                                    ? AfColors.brandPrimary
                                    : AfColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              trailing,
            ],
          ),
        ),
        Container(height: 1, color: const Color(0x14000000)),
      ],
    );
  }
}

class _UsersTable extends ConsumerWidget {
  const _UsersTable();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final pageAsync = ref.watch(adminUsersPageProvider);
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 800;

    return pageAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: AfColors.brandPrimary),
      ),
      error: (error, _) => Center(
        child: AfEmptyState(
          icon: Icons.cloud_off_outlined,
          message: error is ApiException ? error.message : l10n.errorNetwork,
          action: AfButton(
            label: l10n.healthRetry,
            expanded: false,
            onPressed: () => ref.invalidate(adminUsersPageProvider),
          ),
        ),
      ),
      data: (page) {
        final (users, hasNext) = page;
        if (users.isEmpty) {
          return Center(
            child: AfEmptyState(
              icon: Icons.people_outline,
              message: l10n.adminEmpty,
            ),
          );
        }
        final offset = ref.watch(adminUsersOffsetProvider);
        final limit = ref.watch(adminUsersLimitProvider);
        final pageNumber = offset ~/ limit + 1;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AfColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0F000000),
                      blurRadius: 24,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    if (isDesktop)
                      Container(
                        color: const Color(0xFFF8FAFC),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: Text(
                                l10n.adminColUser,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AfColors.textPrimary,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                l10n.adminColRole,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AfColors.textPrimary,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                l10n.adminColStatus,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AfColors.textPrimary,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Text(
                                l10n.adminColActions,
                                textAlign: TextAlign.end,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AfColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Expanded(
                      child: ListView.separated(
                        shrinkWrap: !isDesktop,
                        itemCount: users.length,
                        separatorBuilder: (_, _) => Container(
                          height: 1,
                          color: const Color(0x14000000),
                        ),
                        itemBuilder: (context, index) => _UserRow(
                          user: users[index],
                          compact: !isDesktop,
                        ),
                      ),
                    ),
                    Container(height: 1, color: const Color(0x14000000)),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Text(
                            l10n.adminPerPage(limit),
                            style: const TextStyle(
                              fontSize: 14,
                              color: AfColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: limit,
                              borderRadius: BorderRadius.circular(12),
                              items: const [
                                DropdownMenuItem(
                                  value: 10,
                                  child: Text('10'),
                                ),
                                DropdownMenuItem(
                                  value: 25,
                                  child: Text('25'),
                                ),
                                DropdownMenuItem(
                                  value: 50,
                                  child: Text('50'),
                                ),
                              ],
                              onChanged: (value) {
                                if (value == null) return;
                                ref
                                    .read(adminUsersLimitProvider.notifier)
                                    .state = value;
                                ref
                                    .read(adminUsersOffsetProvider.notifier)
                                    .state = 0;
                              },
                            ),
                          ),
                          const Spacer(),
                          Text(
                            l10n.adminPageN(pageNumber),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AfColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _PageArrow(
                            icon: Icons.chevron_left,
                            enabled: offset > 0,
                            onTap: () {
                              final previous =
                                  (offset - limit).clamp(0, offset);
                              ref.read(adminUsersOffsetProvider.notifier).state =
                                  previous;
                            },
                          ),
                          const SizedBox(width: 8),
                          _PageArrow(
                            icon: Icons.chevron_right,
                            enabled: hasNext,
                            onTap: () {
                              ref.read(adminUsersOffsetProvider.notifier).state =
                                  offset + limit;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PageArrow extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _PageArrow({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled ? AfColors.surface : const Color(0xFFF1F5F9),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: enabled ? onTap : null,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AfColors.border),
          ),
          child: Icon(
            icon,
            size: 20,
            color: enabled
                ? AfColors.textPrimary
                : AfColors.textSecondary.withValues(alpha: 0.4),
          ),
        ),
      ),
    );
  }
}

class _UserRow extends ConsumerWidget {
  final UserAccount user;
  final bool compact;

  const _UserRow({required this.user, required this.compact});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final contact = user.email ?? user.phone ?? '';
    final parts = user.fullName.trim().split(RegExp(r'\s+'));
    final initials = parts
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();
    final suspended = user.status == 'suspended';

    final identity = Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: AfColors.brandPrimarySoft,
          child: Text(
            initials.isEmpty ? '?' : initials,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AfColors.brandPrimaryDark,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.fullName,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AfColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              if (contact.isNotEmpty)
                Text(
                  contact,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AfColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );

    if (compact) {
      return Material(
        type: MaterialType.transparency,
        child: ListTile(
          onTap: () => _showRolesSheet(context, ref, l10n),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 8,
          ),
          leading: CircleAvatar(
            radius: 20,
            backgroundColor: AfColors.brandPrimarySoft,
            child: Text(
              initials.isEmpty ? '?' : initials,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AfColors.brandPrimaryDark,
              ),
            ),
          ),
          title: Text(user.fullName),
          subtitle: Text(
            [
              if (contact.isNotEmpty) contact,
              user.roles.map((r) => roleLabel(l10n, r)).join(', '),
              suspended ? l10n.adminSuspended : l10n.adminActive,
            ].join(' · '),
          ),
          trailing: const Icon(Icons.edit_outlined, size: 20),
        ),
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => _showRolesSheet(context, ref, l10n),
        child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            Expanded(flex: 4, child: identity),
            Expanded(
              flex: 2,
              child: Text(
                user.roles.isEmpty
                    ? '-'
                    : user.roles.map((r) => roleLabel(l10n, r)).join(', '),
                style: const TextStyle(
                  fontSize: 14,
                  color: AfColors.textPrimary,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Container(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: suspended
                        ? AfColors.accentHealthSoft
                        : const Color(0xFFDCF2E1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    suspended ? l10n.adminSuspended : l10n.adminActive,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: suspended
                          ? AfColors.accentHealth
                          : const Color(0xFF166534),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    tooltip: l10n.adminColRole,
                    onPressed: () => _showRolesSheet(context, ref, l10n),
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: AfColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  void _showRolesSheet(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    final selected = {...user.roles};
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        var saving = false;
        var error = '';
        return StatefulBuilder(
          builder: (sheetContext, setState) {
            Future<void> save() async {
              setState(() {
                saving = true;
                error = '';
              });
              try {
                await ref
                    .read(adminRepositoryProvider)
                    .setRoles(userId: user.id, roles: selected.toList());
                ref.invalidate(adminUsersPageProvider);
                if (sheetContext.mounted) Navigator.of(sheetContext).pop();
              } on ApiException catch (e) {
                setState(() {
                  saving = false;
                  error = e.message;
                });
              }
            }

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  24,
                  24,
                  24 + MediaQuery.of(sheetContext).viewInsets.bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.adminRolesTitle(user.fullName),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AfColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final code in _roleCodes) ...[
                      CheckboxListTile(
                        value: selected.contains(code),
                        onChanged: (checked) => setState(() {
                          if (checked == true) {
                            selected.add(code);
                          } else {
                            selected.remove(code);
                          }
                        }),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                        activeColor: AfColors.brandPrimary,
                        title: Text(
                          roleLabel(l10n, code),
                          style: const TextStyle(
                            fontSize: 15,
                            color: AfColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                    if (error.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        error,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AfColors.accentHealth,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    AfButton(
                      label: l10n.adminSaveRoles,
                      onPressed: saving ? null : save,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
