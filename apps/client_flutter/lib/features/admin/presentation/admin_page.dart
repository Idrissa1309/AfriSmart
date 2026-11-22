import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/network/api_exception.dart';
import '../../../shared/widgets/af_button.dart';
import '../../../shared/widgets/af_empty_state.dart';
import '../../../shared/widgets/af_text_field.dart';
import '../../auth/data/dto.dart';
import '../providers/admin_providers.dart';

const _roleCodes = ['user', 'contributor', 'expert', 'admin'];

String roleLabel(AppLocalizations l10n, String code) => switch (code) {
      'user' => l10n.adminRoleUser,
      'contributor' => l10n.adminRoleContributor,
      'expert' => l10n.adminRoleExpert,
      'admin' => l10n.adminRoleAdmin,
      _ => code,
    };

class AdminPage extends ConsumerWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final usersAsync = ref.watch(adminUsersProvider);

    return Scaffold(
      backgroundColor: AfColors.page,
      appBar: AppBar(title: Text(l10n.adminTitle)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
            child: Text(
              l10n.adminSubtitle,
              style: const TextStyle(
                fontSize: 15,
                color: AfColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: AfTextField(
              label: l10n.adminSearchHint,
              prefixIcon: Icons.search,
              onChanged: (value) =>
                  ref.read(adminUsersQueryProvider.notifier).state =
                      value.trim(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: usersAsync.when(
              loading: () => const Center(
                child:
                    CircularProgressIndicator(color: AfColors.brandPrimary),
              ),
              error: (error, _) => Center(
                child: AfEmptyState(
                  icon: Icons.cloud_off_outlined,
                  message:
                      error is ApiException ? error.message : l10n.errorNetwork,
                  action: AfButton(
                    label: l10n.healthRetry,
                    expanded: false,
                    onPressed: () => ref.invalidate(adminUsersProvider),
                  ),
                ),
              ),
              data: (users) {
                if (users.isEmpty) {
                  return AfEmptyState(
                    icon: Icons.people_outline,
                    message: l10n.adminEmpty,
                  );
                }
                return RefreshIndicator(
                  color: AfColors.brandPrimary,
                  onRefresh: () async => ref.refresh(adminUsersProvider.future),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    itemCount: users.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => _AdminUserCard(
                      user: users[index],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminUserCard extends ConsumerWidget {
  final UserAccount user;

  const _AdminUserCard({required this.user});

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

    return Material(
      color: AfColors.surface,
      borderRadius: BorderRadius.circular(AfRadii.card),
      child: InkWell(
        onTap: () => _showRolesSheet(context, ref, l10n),
        borderRadius: BorderRadius.circular(AfRadii.card),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AfRadii.card),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x0F000000), blurRadius: 24, offset: Offset(0, 8)),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AfColors.brandPrimarySoft,
                child: Text(
                  initials.isEmpty ? '?' : initials,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AfColors.brandPrimaryDark,
                  ),
                ),
              ),
              const SizedBox(width: 14),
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
                    if (contact.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        contact,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AfColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final role in user.roles)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: AfColors.brandPrimarySoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              roleLabel(l10n, role),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AfColors.brandPrimaryDark,
                              ),
                            ),
                          ),
                        if (user.status == 'suspended')
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: AfColors.accentHealthSoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              l10n.adminSuspended,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AfColors.accentHealth,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.manage_accounts_outlined,
                  color: AfColors.textSecondary),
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
                ref.invalidate(adminUsersProvider);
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
