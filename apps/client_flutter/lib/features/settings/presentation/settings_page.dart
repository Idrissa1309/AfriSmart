import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/generated/app_localizations.dart';
import '../../../app/theme/tokens.dart';
import '../../../shared/widgets/af_button.dart';
import '../../../shared/widgets/af_empty_state.dart';
import '../providers/preferences_providers.dart';
import 'preferences_card.dart';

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
              data: (prefs) => PreferencesCard(prefs: prefs),
            ),
          ),
        ),
      ),
    );
  }
}

