import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/af_button.dart';
import '../../../shared/widgets/af_confirm_dialog.dart';
import '../../../shared/widgets/af_empty_state.dart';
import '../../../shared/widgets/af_text_field.dart';
import '../../../app/router/routes.dart';
import '../../auth/providers/auth_controller.dart';
import '../providers/preferences_providers.dart';
import 'preferences_card.dart';
import 'session_management_section.dart';

enum _ProfileTab { informations, preferences, securite }

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  bool _saving = false;
  bool _verifyingEmail = false;
  bool _exportingData = false;
  bool _deletingAccount = false;
  String? _error;
  _ProfileTab _tab = _ProfileTab.informations;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).value;
    _name = TextEditingController(text: user?.fullName ?? '');
    _email = TextEditingController(text: user?.email ?? '');
    _phone = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final email = _email.text.trim();
    final phone = _phone.text.trim();
    try {
      await ref
          .read(authControllerProvider.notifier)
          .updateProfile(
            fullName: _name.text.trim(),
            email: email.isEmpty ? null : email,
            phone: phone.isEmpty ? null : phone,
          );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
      }
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _verifyEmail() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _verifyingEmail = true;
      _error = null;
    });

    try {
      final devCode = await ref
          .read(authControllerProvider.notifier)
          .requestEmailVerification();
      if (!mounted) return;

      final codeController = TextEditingController(text: devCode ?? '');
      try {
        final code = await showDialog<String>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.profileEmailVerificationTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.profileEmailVerificationInstructions),
                if (devCode != null) ...[
                  const SizedBox(height: 12),
                  Text(l10n.profileEmailVerificationDevCode(devCode)),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: codeController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: InputDecoration(
                    labelText: l10n.fieldVerificationCode,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () =>
                    Navigator.pop(dialogContext, codeController.text.trim()),
                child: Text(l10n.profileEmailVerificationConfirm),
              ),
            ],
          ),
        );
        if (code == null) return;
        await ref
            .read(authControllerProvider.notifier)
            .confirmEmailVerification(code);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.profileEmailVerifiedSuccess)),
          );
        }
      } finally {
        codeController.dispose();
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _verifyingEmail = false);
    }
  }

  Future<void> _exportData() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _exportingData = true);
    try {
      final bytes = await ref
          .read(authControllerProvider.notifier)
          .exportPersonalData();
      await FileSaver.instance.saveFile(
        name: 'afrismart-data-export',
        bytes: bytes,
        fileExtension: 'json',
        mimeType: MimeType.custom,
        customMimeType: 'application/json',
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.profileDataExportSuccess)));
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.profileDataExportError)));
      }
    } finally {
      if (mounted) setState(() => _exportingData = false);
    }
  }

  Future<void> _logout() async {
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

  Future<void> _deleteAccount() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await AfConfirmDialog.show(
      context,
      title: l10n.profileDeleteAccountConfirmTitle,
      body: l10n.profileDeleteAccountConfirmBody,
      confirmLabel: l10n.profileDeleteAccount,
      cancelLabel: l10n.cancel,
      danger: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _deletingAccount = true);
    try {
      final result = await ref
          .read(authControllerProvider.notifier)
          .requestAccountDeletion();
      if (!mounted) return;

      final purgeDate = DateTime.parse(
        result['purge_at'] as String,
      ).toLocal().toString();
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.profileDeleteAccount),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.profileDeleteAccountScheduled(purgeDate)),
              const SizedBox(height: 12),
              SelectableText(
                l10n.profileDeleteAccountToken(
                  result['cancellation_token'] as String,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                result['cancellation_email_sent'] == true
                    ? l10n.profileDeleteAccountEmailSent
                    : l10n.profileDeleteAccountEmailNotSent,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      );
      if (mounted) {
        ref.read(authControllerProvider.notifier).forceLogout();
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _deletingAccount = false);
    }
  }

  String _roleLabel(AppLocalizations l10n, String role) => switch (role) {
    'admin' => l10n.adminRoleAdmin,
    'expert' => l10n.adminRoleExpert,
    'contributor' => l10n.adminRoleContributor,
    _ => l10n.adminRoleUser,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authControllerProvider).value;
    final name = user?.fullName ?? '';
    final contact = user?.email ?? user?.phone ?? '';
    final hasEmail = user?.email?.isNotEmpty ?? false;
    final emailVerified = user?.emailVerified ?? false;
    final roles = user?.roles ?? const [];
    final isAdmin = roles.contains('admin');
    final canEditContent = roles.any(
      (role) => const ['contributor', 'expert', 'admin'].contains(role),
    );
    final parts = name.trim().split(RegExp(r'\s+'));
    final initials = parts
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    return Scaffold(
      backgroundColor: AfColors.page,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Text(
                l10n.profileTitle,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AfColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 14),
            _ProfileTabBar(
              active: _tab,
              onSelect: (value) => setState(() => _tab = value),
            ),
            Expanded(
              child: switch (_tab) {
                _ProfileTab.informations => _buildInformations(
                  l10n: l10n,
                  name: name,
                  contact: contact,
                  hasEmail: hasEmail,
                  emailVerified: emailVerified,
                  roles: List<String>.from(roles),
                  initials: initials,
                ),
                _ProfileTab.preferences => const _PreferencesTab(),
                _ProfileTab.securite => _buildSecurite(
                  l10n,
                  isAdmin,
                  canEditContent,
                ),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInformations({
    required AppLocalizations l10n,
    required String name,
    required String contact,
    required bool hasEmail,
    required bool emailVerified,
    required List<String> roles,
    required String initials,
  }) {
    final width = MediaQuery.sizeOf(context).width;

    final identityCard = Container(
      width: width >= 900 ? 300 : double.infinity,
      padding: const EdgeInsets.all(24),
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
          CircleAvatar(
            radius: 56,
            backgroundColor: AfColors.brandPrimarySoft,
            child: Text(
              initials.isEmpty ? '?' : initials,
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w800,
                color: AfColors.brandPrimaryDeep,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AfColors.textPrimary,
            ),
          ),
          if (contact.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              contact,
              style: const TextStyle(
                fontSize: 15,
                color: AfColors.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (hasEmail) ...[
            const SizedBox(height: 8),
            Text(
              emailVerified
                  ? l10n.profileEmailVerified
                  : l10n.profileEmailUnverified,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: emailVerified
                    ? AfColors.brandPrimary
                    : AfColors.accentWarning,
              ),
            ),
            if (!emailVerified) ...[
              const SizedBox(height: 4),
              TextButton(
                onPressed: _verifyingEmail ? null : _verifyEmail,
                child: _verifyingEmail
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.profileVerifyEmail),
              ),
            ],
          ],
          if (roles.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final role in roles)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCF2E1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      _roleLabel(l10n, role),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AfColors.brandPrimaryDeep,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );

    final formCard = Container(
      padding: const EdgeInsets.all(24),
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
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AfTextField(
              label: l10n.fieldFullName,
              controller: _name,
              validator: Validators.fullName,
            ),
            const SizedBox(height: 14),
            AfTextField(
              label: l10n.fieldEmail,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? null
                  : Validators.email(value),
            ),
            const SizedBox(height: 14),
            AfTextField(
              label: l10n.fieldPhone,
              controller: _phone,
              keyboardType: TextInputType.phone,
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? null
                  : Validators.identifier(value),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.profileLanguage,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AfColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            InputDecorator(
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
              child: Text(l10n.settingsLanguageValue),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(
                  fontSize: 13,
                  color: AfColors.accentHealth,
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: AfButton(
                label: l10n.profileUpdate,
                loading: _saving,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: width >= 900
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                identityCard,
                const SizedBox(width: 16),
                Expanded(child: formCard),
              ],
            )
          : Column(
              children: [identityCard, const SizedBox(height: 16), formCard],
            ),
    );
  }

  Widget _buildSecurite(
    AppLocalizations l10n,
    bool isAdmin,
    bool canEditContent,
  ) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Container(
            padding: const EdgeInsets.all(24),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.profileTabSecurity,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AfColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.profileSecurityNote,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AfColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                const SessionManagementSection(),
                const SizedBox(height: 20),
                if (canEditContent)
                  Material(
                    type: MaterialType.transparency,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AfColors.brandPrimarySoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.edit_note_outlined,
                          color: AfColors.brandPrimary,
                        ),
                      ),
                      title: Text(
                        l10n.editorialTitle,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AfColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(l10n.editorialSubtitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(Routes.editorialAdministration),
                    ),
                  ),
                if (isAdmin)
                  Material(
                    type: MaterialType.transparency,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AfColors.brandPrimarySoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.admin_panel_settings_outlined,
                          color: AfColors.brandPrimary,
                        ),
                      ),
                      title: Text(
                        l10n.adminTitle,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AfColors.textPrimary,
                        ),
                      ),
                      subtitle: Text(l10n.adminSubtitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/app/administration'),
                    ),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: AfButton(
                    label: l10n.profileExportData,
                    loading: _exportingData,
                    onPressed: _exportData,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: AfButton(
                    label: l10n.profileDeleteAccount,
                    loading: _deletingAccount,
                    variant: AfButtonVariant.danger,
                    onPressed: _deleteAccount,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: AfButton(
                    label: l10n.logout,
                    variant: AfButtonVariant.danger,
                    onPressed: _logout,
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

class _PreferencesTab extends ConsumerWidget {
  const _PreferencesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final prefsAsync = ref.watch(preferencesProvider);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: prefsAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AfColors.brandPrimary),
            ),
            error: (error, _) => Center(
              child: AfEmptyState(
                icon: Icons.cloud_off_outlined,
                message: l10n.errorNetwork,
                action: AfButton(
                  label: l10n.healthRetry,
                  expanded: false,
                  onPressed: () => ref.invalidate(preferencesProvider),
                ),
              ),
            ),
            data: (prefs) => PreferencesCard(prefs: prefs),
          ),
        ),
      ),
    );
  }
}

class _ProfileTabBar extends StatelessWidget {
  final _ProfileTab active;
  final ValueChanged<_ProfileTab> onSelect;

  const _ProfileTabBar({required this.active, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tabs = {
      _ProfileTab.informations: l10n.profileInfoTitle,
      _ProfileTab.preferences: l10n.profileTabPreferences,
      _ProfileTab.securite: l10n.profileTabSecurity,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              for (final entry in tabs.entries)
                GestureDetector(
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
            ],
          ),
        ),
        Container(height: 1, color: const Color(0x14000000)),
      ],
    );
  }
}
