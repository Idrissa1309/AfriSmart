import 'package:flutter/material.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../shared/widgets/af_card.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AfColors.page,
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AfCard(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.language_outlined,
                            color: AfColors.brandPrimary),
                        title: Text(l10n.settingsLanguage),
                        trailing: Text(
                          l10n.settingsLanguageValue,
                          style: const TextStyle(
                            color: AfColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const Divider(height: 1, indent: 56),
                      ListTile(
                        leading: const Icon(Icons.payments_outlined,
                            color: AfColors.brandPrimary),
                        title: Text(l10n.settingsCurrency),
                        trailing: Text(
                          l10n.settingsCurrencyValue,
                          style: const TextStyle(
                            color: AfColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const Divider(height: 1, indent: 56),
                      ListTile(
                        leading: const Icon(Icons.straighten_outlined,
                            color: AfColors.brandPrimary),
                        title: Text(l10n.settingsUnits),
                        trailing: Text(
                          l10n.settingsUnitsValue,
                          style: const TextStyle(
                            color: AfColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const Divider(height: 1, indent: 56),
                      SwitchListTile(
                        secondary: const Icon(Icons.notifications_outlined,
                            color: AfColors.brandPrimary),
                        title: Text(l10n.settingsNotifications),
                        value: false,
                        onChanged: (value) {},
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.phaseUpcoming,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AfColors.textSecondary,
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
