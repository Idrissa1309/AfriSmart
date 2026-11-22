import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/router/routes.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/af_button.dart';
import '../../../shared/widgets/af_card.dart';
import '../../../shared/widgets/af_confirm_dialog.dart';
import '../../../shared/widgets/af_text_field.dart';
import '../../auth/providers/auth_controller.dart';

const _locales = <String, String>{
  'fr': 'Français',
  'wo': 'Wolof',
  'en': 'English',
};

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
  String? _locale;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).value;
    _name = TextEditingController(text: user?.fullName ?? '');
    _email = TextEditingController(text: user?.email ?? '');
    _phone = TextEditingController(text: user?.phone ?? '');
    _locale = (user?.locale.isNotEmpty ?? false) ? user!.locale : 'fr';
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
            locale: _locale,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authControllerProvider).value;
    final name = user?.fullName ?? '';
    final contact = user?.email ?? user?.phone ?? '';
    final roles = user?.roles ?? const [];
    final isAdmin = roles.contains('admin');
    final parts = name.trim().split(RegExp(r'\s+'));
    final initials = parts
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    return Scaffold(
      backgroundColor: AfColors.page,
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AfCard(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: AfColors.brandPrimarySoft,
                        child: Text(
                          initials.isEmpty ? '?' : initials,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AfColors.brandPrimaryDark,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AfColors.textPrimary,
                        ),
                      ),
                      if (contact.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          contact,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AfColors.textSecondary,
                          ),
                        ),
                      ],
                      if (roles.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final role in roles)
                              Chip(
                                label: Text(role),
                                backgroundColor: AfColors.brandPrimarySoft,
                                labelStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AfColors.brandPrimaryDark,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AfCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.profileInfoTitle,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AfColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        AfTextField(
                          label: l10n.fieldFullName,
                          controller: _name,
                          prefixIcon: Icons.person_outline,
                          validator: Validators.fullName,
                        ),
                        const SizedBox(height: 12),
                        AfTextField(
                          label: l10n.fieldEmail,
                          controller: _email,
                          prefixIcon: Icons.mail_outline,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                              ? null
                              : Validators.email(value),
                        ),
                        const SizedBox(height: 12),
                        AfTextField(
                          label: l10n.fieldPhone,
                          controller: _phone,
                          prefixIcon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                              ? null
                              : Validators.identifier(value),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _locale,
                          decoration: InputDecoration(
                            labelText: l10n.profileLanguage,
                            prefixIcon: const Icon(Icons.language_outlined),
                            border: const OutlineInputBorder(),
                          ),
                          items: [
                            for (final entry in _locales.entries)
                              DropdownMenuItem(
                                value: entry.key,
                                child: Text(entry.value),
                              ),
                          ],
                          onChanged: (value) =>
                              setState(() => _locale = value ?? 'fr'),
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
                        AfButton(
                          label: l10n.profileSave,
                          onPressed: _saving ? null : _save,
                        ),
                      ],
                    ),
                  ),
                ),
                if (isAdmin) ...[
                  const SizedBox(height: 24),
                  AfCard(
                    child: Material(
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
                        onTap: () => context.push(Routes.administration),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                AfButton(
                  label: l10n.logout,
                  variant: AfButtonVariant.danger,
                  onPressed: _logout,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
