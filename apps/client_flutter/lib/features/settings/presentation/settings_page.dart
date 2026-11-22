import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../shared/widgets/af_button.dart';
import '../../../shared/widgets/af_card.dart';
import '../../../shared/widgets/af_empty_state.dart';
import '../data/preferences_dto.dart';
import '../providers/preferences_providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final prefsAsync = ref.watch(preferencesProvider);

    return Scaffold(
      backgroundColor: AfColors.page,
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: Center(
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
              data: (prefs) => _PreferencesCard(prefs: prefs),
            ),
          ),
        ),
      ),
    );
  }
}

class _PreferencesCard extends ConsumerWidget {
  final Preferences prefs;

  const _PreferencesCard({required this.prefs});

  static const _languages = <String, String>{
    'fr': 'Français',
    'wo': 'Wolof',
    'en': 'English',
  };
  static const _currencies = ['XOF', 'XAF', 'GNF', 'EUR'];
  static const _unitCodes = ['metric', 'imperial'];

  Future<void> _update(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> data,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    await ref.read(preferencesRepositoryProvider).update(data);
    ref.invalidate(preferencesProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.settingsSaved)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    String unitLabel(String code) => code == 'metric'
        ? l10n.settingsUnitsMetric
        : l10n.settingsUnitsImperial;

    return AfCard(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Material(
            type: MaterialType.transparency,
            child: ListTile(
              leading: const Icon(
                Icons.language_outlined,
                color: AfColors.brandPrimary,
              ),
              title: Text(l10n.settingsLanguage),
              trailing: DropdownButton<String>(
                value: _languages.containsKey(prefs.language)
                    ? prefs.language
                    : 'fr',
                items: [
                  for (final entry in _languages.entries)
                    DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    _update(context, ref, {'language': value});
                  }
                },
                underline: const SizedBox.shrink(),
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: AfColors.textSecondary,
                ),
              ),
            ),
          ),
          const Divider(height: 1, indent: 56),
          Material(
            type: MaterialType.transparency,
            child: ListTile(
              leading: const Icon(
                Icons.payments_outlined,
                color: AfColors.brandPrimary,
              ),
              title: Text(l10n.settingsCurrency),
              trailing: DropdownButton<String>(
                value: prefs.currency,
                items: [
                  for (final currency in _currencies)
                    DropdownMenuItem(value: currency, child: Text(currency)),
                ],
                onChanged: (value) {
                  if (value != null) {
                    _update(context, ref, {'currency': value});
                  }
                },
                underline: const SizedBox.shrink(),
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: AfColors.textSecondary,
                ),
              ),
            ),
          ),
          const Divider(height: 1, indent: 56),
          Material(
            type: MaterialType.transparency,
            child: ListTile(
              leading: const Icon(
                Icons.straighten_outlined,
                color: AfColors.brandPrimary,
              ),
              title: Text(l10n.settingsUnits),
              trailing: DropdownButton<String>(
                value: _unitCodes.contains(prefs.unitsProfile)
                    ? prefs.unitsProfile
                    : 'metric',
                items: [
                  for (final code in _unitCodes)
                    DropdownMenuItem(value: code, child: Text(unitLabel(code))),
                ],
                onChanged: (value) {
                  if (value != null) {
                    _update(context, ref, {'units_profile': value});
                  }
                },
                underline: const SizedBox.shrink(),
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: AfColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
